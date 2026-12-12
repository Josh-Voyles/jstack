#!/usr/bin/env bash
# Worktree audit. Uses local evidence by default and never removes anything.
# Emits a table sorted by size with a suggested bucket.
#
# Usage: worktree-audit.sh [-b|--base <ref>] [--fetch] [--forge] [repo-path]
#   repo-path defaults to the current repo.
#   -b checks exact HEAD ancestry against this base commit. Default: origin/HEAD,
#      then origin/main, origin/mainline, origin/master. Pass -b for other targets.
#   --fetch refreshes the selected origin tracking branch (updates local refs).
#   --forge queries github.com or the configured GH_HOST; matches are advisory.
set -euo pipefail

base=""
fetch=no
forge=no
while [[ $# -gt 0 ]]; do
	case "$1" in
	-b|--base)
		if [[ -z "${2:-}" || "$2" == -* ]]; then
			printf 'error: %s needs a ref\n' "$1" >&2
			exit 2
		fi
		base="$2"
		shift 2
		;;
	--fetch) fetch=yes; shift ;;
	--forge) forge=yes; shift ;;
	--) shift; break ;;
	-h|--help)
		sed -n '2,/^set -/p' "$0" | sed '$d; s/^# \{0,1\}//'
		exit 0
		;;
	-*)
		printf 'error: unknown option: %s\n' "$1" >&2
		exit 2
		;;
	*)
		break
		;;
	esac
done

if [[ $# -gt 1 ]]; then
	printf 'error: expected at most one repo path; put options first\n' >&2
	exit 2
fi

# Inspect the named checkout and the commit graph without index refreshes or local grafts.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_IMPLICIT_WORK_TREE
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1
export GIT_NO_REPLACE_OBJECTS=1 GIT_GRAFT_FILE=''
repo="${1:-$(git rev-parse --show-toplevel 2>/dev/null || true)}"
if [[ -z "$repo" ]]; then
	printf 'not in a git repo; pass a repo path\n' >&2
	exit 1
fi
CDPATH='' cd -- "$repo" >/dev/null || exit 1
if ! common_dir=$(git rev-parse --git-common-dir 2>/dev/null) ||
	! common_dir=$(CDPATH='' cd -P -- "$common_dir" >/dev/null && pwd -P); then
	printf 'error: not a git repo: %s\n' "$repo" >&2
	exit 1
fi

origin_head=$(git symbolic-ref --quiet refs/remotes/origin/HEAD 2>/dev/null || true)
if [[ -z "$base" ]]; then
	for cand in "$origin_head" refs/remotes/origin/{main,mainline,master}; do
		if [[ "$cand" == refs/remotes/origin/* ]] && GIT_ALLOW_PROTOCOL='' git show-ref --verify --quiet "$cand"; then
			base="$cand"
			break
		fi
	done
elif [[ "$base" == origin/* ]]; then
	base="refs/remotes/$base"
fi

fetch_state=skipped
if [[ "$fetch" == yes ]]; then
	target="${base:-$origin_head}"
	if [[ "$target" == refs/remotes/origin/HEAD ]]; then
		target="$origin_head"
	fi
	source_ref="refs/heads/${target#refs/remotes/origin/}"
	if [[ "$target" == refs/remotes/origin/* ]] && git check-ref-format "$source_ref" \
		&& git remote get-url origin >/dev/null 2>&1 \
		&& ! git symbolic-ref --quiet "$target" >/dev/null 2>&1 \
		&& GIT_TERMINAL_PROMPT=0 git fetch --quiet --no-auto-maintenance --no-recurse-submodules \
			--no-prune --no-prune-tags --no-tags --no-write-fetch-head --no-write-commit-graph \
			--refmap= origin "+$source_ref:$target" 2>/dev/null; then
		base="$target"
		fetch_state=refreshed
	else
		fetch_state=unavailable
		printf 'warn: base refresh unavailable; pass -b origin/<branch> for a fetchable base\n' >&2
	fi
fi
# Also block transport in Git versions that do not honor GIT_NO_LAZY_FETCH.
export GIT_ALLOW_PROTOCOL=
base_oid=""
if [[ -n "$base" ]]; then
	# rev-parse can succeed with a warning about an ambiguous ref.
	resolved=$(git -c core.warnAmbiguousRefs=true rev-parse --verify "${base}^{commit}" 2>&1) || resolved=""
	if [[ "$resolved" =~ ^[0-9a-f]+$ ]]; then
		base_oid="$resolved"
	fi
fi

# GNU coreutils (Linux, Homebrew gnubin) reads `stat -f` as file system status
# and `date -r` as a file, so pick the stat and date flags once.
if stat -c %Y / >/dev/null 2>&1; then
	stat_fmt=(-c %Y)
	fmt_day() { date -d "@$1" '+%Y-%m-%d'; }
else
	stat_fmt=(-f %m)
	fmt_day() { date -r "$1" '+%Y-%m-%d'; }
fi

# Read one forge snapshot when requested. Never infer landing from a PR match.
forge_state=skipped
if [[ "$forge" == yes ]]; then
	forge_state=unavailable
	origin_url=$(git remote get-url origin 2>/dev/null || true)
	forge_repo=""
	case "$origin_url" in
	https://*) forge_repo="${origin_url#https://}" ;;
	ssh://git@*) forge_repo="${origin_url#ssh://git@}" ;;
	git@*:*)
		forge_repo="${origin_url#git@}"
		forge_repo="${forge_repo%%:*}/${forge_repo#*:}"
		;;
	esac
	forge_repo="${forge_repo%/}"
	forge_repo="${forge_repo%.git}"
	if [[ "${forge_repo%%/*}" != github.com && "${forge_repo%%/*}" != "${GH_HOST:-github.com}" ]]; then
		printf 'warn: origin is not a configured GitHub host; confirm review state separately\n' >&2
	elif [[ "$forge_repo" =~ ^[A-Za-z0-9.-]+/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] \
		&& command -v jq >/dev/null 2>&1 && command -v gh >/dev/null 2>&1 \
		&& prs=$(GH_PROMPT_DISABLED=1 gh pr list --repo "$forge_repo" --state all --limit 1000 \
			--json number,state,isDraft,headRefName 2>/dev/null) \
		&& jq -e 'type == "array" and all(.[]; (.headRefName | type) == "string"
			and (.number | type) == "number" and (.state | type) == "string")' >/dev/null 2>&1 <<< "$prs"; then
		forge_state=checked
	fi
fi

oc_state=unavailable
if command -v jq >/dev/null 2>&1 && command -v opencode >/dev/null 2>&1 \
	&& oc_sessions=$(opencode session list --format json 2>/dev/null) \
	&& jq -e 'type == "array"' >/dev/null 2>&1 <<< "$oc_sessions"; then
	oc_state=checked
fi

transcript_mtime() {
	local path slug basic file
	local wt="$1" projects="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects"
	local dirs=()
	if [[ -n "${TRANSCRIPTS_DIR:-}" ]]; then
		[[ -d "$TRANSCRIPTS_DIR" ]] || return 1
		dirs=("$TRANSCRIPTS_DIR")
	else
		for path in "$main_wt" "$wt"; do
			slug=$(printf '%s' "$path" | sed 's#[^a-zA-Z0-9-]#-#g')
			basic=$(printf '%s' "$path" | sed 's#[/.]#-#g')
			if [[ -d "$projects/$slug" ]]; then
				dirs+=("$projects/$slug")
			fi
			if [[ "$basic" != "$slug" && -d "$projects/$basic" ]]; then
				dirs+=("$projects/$basic")
			fi
		done
	fi
	[[ ${#dirs[@]} -gt 0 ]] || return 1
	# The following slash or quote keeps sibling worktree names distinct.
	{ rg --no-config -l0 -F -e "${wt}/" -e "${wt}\"" -- "${dirs[@]}" || [[ $? -eq 1 ]]; } \
		| while IFS= read -r -d '' file; do
			stat "${stat_fmt[@]}" "$file" || exit 1
		done | sort -rn | sed -n '1p'
}

worktree_gitdir() {
	local wt="$1" dir top backlink
	[[ -f "$wt/.git" && ! -L "$wt/.git" && ! -L "$wt" ]] || return 1
	dir=$(git -C "$wt" rev-parse --absolute-git-dir 2>/dev/null) || return 1
	[[ "$dir" == "$common_dir"/worktrees/* ]] || return 1
	top=$(git -C "$wt" rev-parse --show-toplevel 2>/dev/null) || return 1
	[[ "$wt" -ef "$top" ]] || return 1
	backlink=$(cat "$dir/gitdir" 2>/dev/null) || return 1
	[[ "$backlink" == /* ]] || backlink="$dir/$backlink"
	[[ "$wt/.git" -ef "$backlink" ]] || return 1
	printf '%s\n' "$dir"
}

worktree_state() {
	local wt="$1" dir="$2" marker porcelain state
	# shortcut: Git touches shared indexes even without optional locks; hold until Git can inspect them without writes.
	for marker in "$dir"/sharedindex.*; do
		if [[ -e "$marker" || -L "$marker" ]]; then
			printf 'unavailable:split-index\n'
			return
		fi
	done
	# Porcelain can be empty while a Git operation is paused.
	for marker in "$dir"/{locked,index.lock,HEAD.lock,MERGE_HEAD,CHERRY_PICK_HEAD,REVERT_HEAD,BISECT_START,rebase-merge,rebase-apply,sequencer}; do
		if [[ -e "$marker" || -L "$marker" ]]; then
			printf 'unavailable:locked-or-in-progress\n'
			return
		fi
	done

	# Hold submodules before status can read their indexes.
	state=$(git -C "$wt" -c core.fsmonitor=false ls-files -v --stage 2>&1 | awk '
		/^[a-zS] / { hidden = 1 }
		/^. 160000 / { submodule = 1 }
		!/^.[ ]/ { unavailable = 1 }
		END {
			if (unavailable) print "unavailable:index"
			else if (hidden) print "unavailable:index-flags"
			else if (submodule) print "unavailable:submodule"
			else print "clean"
		}
	') || state=unavailable:index
	if [[ "$state" != clean ]]; then
		printf '%s\n' "$state"
		return
	fi

	if ! porcelain=$(git -C "$wt" -c core.fsmonitor=false -c core.untrackedCache=false \
		status --porcelain=v1 --untracked-files=normal --ignored=matching --ignore-submodules=none 2>&1); then
		printf 'unavailable:status\n'
		return
	fi
	awk '
		/^\?\? / { scratch++; next }
		/^!! / { ignored++; next }
		/^[ MADRCUT][ MADRCUT] / { wip++; next }
		NF { unavailable = 1 }
		END {
			if (unavailable) { print "unavailable:status"; exit }
			state = (wip ? "wip:" wip : "")
			if (scratch) state = state (state ? "," : "") "scratch:" scratch
			if (ignored) state = state (state ? "," : "") "ignored:" ignored
			print (state ? state : "clean")
		}
	' <<< "$porcelain"
}

# The NUL-delimited records preserve paths with whitespace, quotes, or newlines.
worktrees=$(mktemp)
trap 'rm -f "$worktrees"' EXIT
if ! git worktree list --porcelain -z > "$worktrees" 2>/dev/null; then
	# shortcut: older Git can quote unusual paths; leave those in review until it supports -z.
	git worktree list --porcelain | while IFS= read -r entry; do
		printf '%s\0' "$entry"
	done > "$worktrees"
fi
IFS= read -r -d '' main_entry < "$worktrees"
main_wt="${main_entry#worktree }"
now=$(date +%s)

printf '# base: %s%s\n' "${base#refs/remotes/}${base:+ }" "(${base_oid:-unavailable; pass -b <ref>})"
printf '# fetch: %s (remote comparisons use local refs)\n' "$fetch_state"
printf '# forge: %s (branch matches are advisory)\n' "$forge_state"
printf '# OpenCode sessions: %s\n' "$oc_state"
printf 'SIZE\tAGE\tMERGED\tDIRTY\tREMOTE\tPR\tLAST_CHAT\tBUCKET\tWORKTREE\tHEAD\n'

while IFS= read -r -d '' entry; do
	case "$entry" in
	'worktree '*) wt="${entry#worktree }"; head=""; head_ref=""; locked=no; prunable=no ;;
	'HEAD '*) head="${entry#HEAD }" ;;
	'branch '*) head_ref="${entry#branch }" ;;
	locked|'locked '*) locked=yes ;;
	prunable|'prunable '*) prunable=yes ;;
	esac
	[[ -z "$entry" && "$wt" != "$main_wt" ]] || continue

	display="$wt"
	if [[ "$wt" == *[[:cntrl:]]* ]]; then
		printf -v display '%q' "$wt"
	fi
	if [[ ! -d "$wt" ]]; then
		bucket=review
		if [[ "$prunable" == yes && "$locked" == no && ! -e "$wt" && ! -L "$wt" ]]; then
			bucket=prunable
		fi
		printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
			'-' '?' 'unavailable' 'missing' 'unavailable' "$forge_state" 'unavailable' "$bucket" "$display" "${head:-unavailable}"
		continue
	fi

	size=$(du -sh "$wt" 2>/dev/null | awk 'NR == 1 { print $1 }') || size=-
	head_ts=$(git log -1 --format='%ct' "$head" -- 2>/dev/null || printf '0')
	if [[ "$head_ts" =~ ^[0-9]+$ ]] && [[ "$head_ts" -gt 0 ]]; then
		age="$(( (now - head_ts) / 86400 ))d"
	else
		age="?"
	fi

	merged=unavailable
	if [[ -n "$base_oid" && "$head" =~ ^[0-9a-f]+$ ]]; then
		if git merge-base --is-ancestor "$head" "$base_oid" 2>/dev/null; then
			merged=YES
		elif [[ $? -eq 1 ]]; then
			merged=no
		fi
	fi

	branch="${head_ref#refs/heads/}"
	if [[ -z "$branch" ]]; then
		remote=detached
	elif git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
		counts=$(git rev-list --left-right --count "refs/remotes/origin/$branch...$head" 2>/dev/null || true)
		if [[ -n "$counts" ]]; then
			IFS=$' \t' read -r behind ahead <<< "$counts"
			if [[ "$behind" -eq 0 && "$ahead" -eq 0 ]]; then
				remote=pushed
			elif [[ "$behind" -eq 0 ]]; then
				remote="ahead${ahead}"
			elif [[ "$ahead" -eq 0 ]]; then
				remote="behind${behind}"
			else
				remote="diverged+${ahead}/-${behind}"
			fi
		else
			remote=unknown
		fi
	else
		remote=no-remote
	fi

	pr="$forge_state"
	if [[ "$forge_state" == checked ]]; then
		pr=$(jq -r --arg b "$branch" '
			[.[] | select(.headRefName == $b) | .state |= ascii_downcase]
			| (map(select(.state == "open" or .state == "draft")) + .)[0]
			| if . == null then "no-match"
			  elif .state == "open" and .isDraft then "#\(.number)/draft"
			  else "#\(.number)/\(.state)"
			  end
		' 2>/dev/null <<< "$prs") || pr=unavailable
	fi

	claude=unavailable
	if command -v rg >/dev/null 2>&1 && last_ts=$(transcript_mtime "$wt" 2>/dev/null); then
		claude=checked
	else
		last_ts=0
	fi
	last_ts="${last_ts:-0}"
	oc="$oc_state"
	if [[ "$oc" == checked ]]; then
		oc_ts=$(jq -r --arg wt "${wt%/}" '
			[
				.[]
				| select(type == "object")
				| (.directory | strings) as $d
				| select($d == $wt or ($d | startswith($wt + "/")))
				| (.updated // (.time | objects | .updated) // .updatedAt // 0)
				| if type == "number" then .
				  elif type == "string" then (tonumber? // (sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601?) // 0)
				  else 0 end
				| if . >= 100000000000 then (. / 1000 | floor) else (. | floor) end
			] | max // 0
		' 2>/dev/null <<< "$oc_sessions") || oc=unavailable
		if [[ "$oc_ts" =~ ^[0-9]+$ && "$oc_ts" -gt "$last_ts" ]]; then
			last_ts="$oc_ts"
		fi
	fi
	last=unavailable
	if [[ "$last_ts" -gt 0 ]]; then
		last=$(fmt_day "$last_ts" 2>/dev/null || printf 'unavailable')
	elif [[ "$claude" == checked && "$oc" == checked ]]; then
		last=none
	fi

	dirty=unavailable:worktree
	if [[ "$prunable" == no && "$head" =~ ^[0-9a-f]+$ ]] && git_dir=$(worktree_gitdir "$wt"); then
		dirty=$(worktree_state "$wt" "$git_dir") || dirty=unavailable:status
		current_ref=$(git -C "$wt" symbolic-ref --quiet HEAD 2>/dev/null) || {
			[[ $? -eq 1 ]] || current_ref=unavailable
		}
		current=$(git -C "$wt" rev-parse --verify --quiet --absolute-git-dir 'HEAD^{commit}' 2>/dev/null) || current=""
		if [[ "$current_ref" != "$head_ref" || "$current" != "$git_dir"$'\n'"$head" ]]; then
			dirty=unavailable:head-changed
			merged=unavailable
		fi
	else
		merged=unavailable
	fi

	bucket=review
	case "$dirty" in
	wip:*) bucket=hold-wip ;;
	scratch:*) bucket=hold-scratch ;;
	ignored:*) bucket=hold-ignored ;;
	clean)
		case "$pr" in
		*/open|*/draft)
			bucket=hold-open-pr
			;;
		*)
			if [[ "$last_ts" -gt 0 && "$last_ts" -ge $((now - 4 * 86400)) ]]; then
				bucket=verify-recent-chat
			elif [[ "$merged" == YES && "$locked" == no && "$fetch_state" != unavailable ]]; then
				bucket=safe
			fi
			;;
		esac
		;;
	esac

	printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
		"$size" "$age" "$merged" "$dirty" "$remote" "$pr" "$last" "$bucket" "$display" "${head:-unavailable}"
done < "$worktrees" | sort -t$'\t' -k1,1 -rh
