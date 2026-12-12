#!/usr/bin/env bash
# Read-only workspace-scoped session locator across Claude Code, OpenCode V2,
# Codex CLI, and Antigravity (note-only for UUID-flat brain directories).
#
# Usage: find-sessions.sh [--days N] [--topic STR] [repo-path]
#   --days N    Only include sessions updated within the last N days (default: 7)
#   --topic STR Case-insensitive fixed-string filter on workspace-matched sessions
#   repo-path   Workspace directory to scope to (default: $PWD)
#
# Output: TSV sorted newest-first:
#   HARNESS<TAB>UPDATED<TAB>ID_OR_PATH<TAB>MATCH
set -euo pipefail

usage() {
	sed -n '2,/^set -/p' "$0" | sed '$d; s/^# \{0,1\}//'
}

days=7
topic=""
repo_arg=""

while [[ $# -gt 0 ]]; do
	case "$1" in
	--days)
		if [[ $# -lt 2 ]]; then
			printf 'error: %s requires a non-negative integer\n' "$1" >&2
			exit 2
		fi
		days="$2"
		shift 2
		;;
	--days=*)
		days="${1#*=}"
		shift
		;;
	--topic)
		if [[ $# -lt 2 ]]; then
			printf 'error: %s requires a string\n' "$1" >&2
			exit 2
		fi
		topic="$2"
		shift 2
		;;
	--topic=*)
		topic="${1#*=}"
		shift
		;;
	-h|--help)
		usage
		exit 0
		;;
	--)
		shift
		break
		;;
	-*)
		printf 'error: unknown option: %s\n' "$1" >&2
		usage >&2
		exit 2
		;;
	*)
		if [[ -n "$repo_arg" ]]; then
			printf 'error: unexpected argument: %s\n' "$1" >&2
			usage >&2
			exit 2
		fi
		repo_arg="$1"
		shift
		;;
	esac
done

if [[ $# -gt 0 ]]; then
	if [[ -n "$repo_arg" || $# -gt 1 ]]; then
		printf 'error: unexpected extra arguments\n' >&2
		usage >&2
		exit 2
	fi
	repo_arg="$1"
fi

if ! [[ "$days" =~ ^[0-9]+$ ]]; then
	printf 'error: --days must be a non-negative integer, got: %s\n' "$days" >&2
	exit 2
fi
days=$((10#$days))

if [[ -z "$repo_arg" ]]; then
	repo_arg="$PWD"
fi
if [[ ! -d "$repo_arg" ]]; then
	printf 'error: directory not found: %s\n' "$repo_arg" >&2
	exit 1
fi
if [[ "$repo_arg" != /* ]]; then
	repo_arg="./$repo_arg"
fi

# Keep a trailing marker so command substitution preserves newlines in paths.
canonical_dir() (
	[[ -d "$1" ]] && CDPATH='' cd -P -- "$1" >/dev/null && /bin/pwd -P && printf '.'
)
if ! repo_phys="$(canonical_dir "$repo_arg" 2>/dev/null)"; then
	printf 'error: cannot resolve directory: %s\n' "$repo_arg" >&2
	exit 1
fi
repo_phys="${repo_phys%$'\n.'}"
repo_logical="$(CDPATH='' cd -L -- "$repo_arg" >/dev/null 2>&1 && printf '%s.' "$PWD")" || repo_logical="${repo_phys}."
repo_logical="${repo_logical%.}"

# Portable stat and date flags across GNU coreutils (Linux) and BSD (macOS).
if stat -c %Y / >/dev/null 2>&1; then
	file_mtime() { stat -c '%Y' "$1" 2>/dev/null; }
	fmt_ts() { date -u -d "@$1" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || printf '1970-01-01T00:00:00Z'; }
	fmt_ymd_utc() { date -u -d "@$1" '+%Y/%m/%d' 2>/dev/null || true; }
	fmt_ymd_local() { date -d "@$1" '+%Y/%m/%d' 2>/dev/null || true; }
else
	file_mtime() { stat -f '%m' "$1" 2>/dev/null; }
	fmt_ts() { date -u -r "$1" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || printf '1970-01-01T00:00:00Z'; }
	fmt_ymd_utc() { date -u -r "$1" '+%Y/%m/%d' 2>/dev/null || true; }
	fmt_ymd_local() { date -r "$1" '+%Y/%m/%d' 2>/dev/null || true; }
fi

has_rg=0
if command -v rg >/dev/null 2>&1; then
	has_rg=1
fi

has_jq=0
if command -v jq >/dev/null 2>&1; then
	has_jq=1
fi

has_python3=0
if command -v python3 >/dev/null 2>&1; then
	has_python3=1
fi

now="$(date +%s)"
cutoff=$((now - days * 86400))

match_label="workspace"
if [[ -n "$topic" ]]; then
	match_label="topic"
fi

rows_file="$(mktemp)"
notes_file=""
cleanup() {
	rm -f "$rows_file" "$notes_file"
}
trap cleanup EXIT
notes_file="$(mktemp)"

partial() {
	printf 'note: %s transcript lookup is partial: %s\n' "$1" "$2" >> "$notes_file"
}

workspace_matches() {
	local harness="$1" cwd="$2" physical
	if [[ "$cwd" != /* ]] || ! physical="$(canonical_dir "$cwd" 2>/dev/null)"; then
		partial "$harness" 'some candidates had missing or unverifiable cwd metadata'
		return 1
	fi
	[[ "$physical" == "$repo_phys"$'\n.' ]]
}

matches_topic() {
	local harness="$1" status=0
	shift
	if [[ -z "$topic" ]]; then
		return 0
	fi
	if [[ "$has_rg" -eq 1 ]]; then
		rg -iqF -- "$topic" "$@" 2>/dev/null || status=$?
	else
		grep -iqF -- "$topic" "$@" 2>/dev/null || status=$?
	fi
	if [[ "$status" -gt 1 ]]; then
		partial "$harness" 'some topic searches failed'
	fi
	return "$status"
}

jsonl_cwd() {
	local harness="$1" file="$2"
	if [[ "$has_jq" -eq 1 ]]; then
		jq -nRre --arg harness "$harness" '
			first(limit(30; inputs) | fromjson? | objects
				| if $harness == "claude" then
					select((.type == "user" or .type == "assistant") and .isSidechain != true) | .cwd
				else
					select(.type == "session_meta")
					| if (.payload | type) == "object" then .payload.cwd else null end
				end)
			| strings | select(index("\u0000") == null) | . + "."
		' "$file"
	else
		# Codex uses its batched Python lookup when available.
		python3 - "$file" <<'PY'
import itertools
import json
import sys

with open(sys.argv[1], "rb") as fh:
    for line in itertools.islice(fh, 30):
        try:
            record = json.loads(line)
        except (ValueError, RecursionError):
            continue
        if (isinstance(record, dict)
                and record.get("type") in ("user", "assistant")
                and record.get("isSidechain") is not True):
            cwd = record.get("cwd")
            if isinstance(cwd, str) and "\0" not in cwd:
                print(f"{cwd}.")
                sys.exit(0)
            break
sys.exit(1)
PY
	fi
}

scan_jsonl_dir() {
	local harness="$1" dir="$2" pattern="$3" f mtime cwd
	while IFS= read -r -d '' f; do
		if ! mtime="$(file_mtime "$f")" || ! [[ "$mtime" =~ ^[0-9]+$ ]]; then
			partial "$harness" 'could not read some transcript modification times'
			continue
		fi
		if [[ "$mtime" -lt "$cutoff" ]]; then
			continue
		fi
		cwd="$(jsonl_cwd "$harness" "$f" 2>/dev/null)" || cwd=""
		if workspace_matches "$harness" "${cwd%.}" && matches_topic "$harness" "$f"; then
			printf '%s\t%s\t%s\t%s\n' "$harness" "$(fmt_ts "$mtime")" "$f" "$match_label" >> "$rows_file"
		fi
	done < <(find "$dir" -maxdepth 1 -type f -name "$pattern" -print0 2>/dev/null ||
		partial "$harness" 'could not list some transcript directories')
}

# ---------------------------------------------------------------------------
# 1. Claude Code (${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/<slug>/*.jsonl)
# ---------------------------------------------------------------------------
claude_projects="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects"
if [[ -d "$claude_projects" ]]; then
	claude_dirs=()
	claude_bases=("$repo_phys")
	if [[ "$repo_logical" != "$repo_phys" ]]; then
		claude_bases+=("$repo_logical")
	fi

	for base_path in "${claude_bases[@]}"; do
		slug_strict="$(printf '%s' "$base_path" | sed 's#[^a-zA-Z0-9-]#-#g')"
		slug_basic="$(printf '%s' "$base_path" | sed 's#[/.]#-#g')"
		for slug in "$slug_strict" "$slug_basic"; do
			cand_dir="$claude_projects/$slug"
			if [[ ! -d "$cand_dir" ]]; then
				continue
			fi
			seen=0
			if [[ ${#claude_dirs[@]} -gt 0 ]]; then
				for existing in "${claude_dirs[@]}"; do
					if [[ "$existing" == "$cand_dir" ]]; then
						seen=1
						break
					fi
				done
			fi
			if [[ "$seen" -eq 0 ]]; then
				claude_dirs+=("$cand_dir")
			fi
		done
	done

	if [[ ${#claude_dirs[@]} -gt 0 ]]; then
		if [[ "$has_jq" -eq 0 && "$has_python3" -eq 0 ]]; then
			partial claude 'jq or python3 is required to check cwd metadata'
		else
			for cdir in "${claude_dirs[@]}"; do
				scan_jsonl_dir claude "$cdir" '*.jsonl'
			done
		fi
	fi
fi

# ---------------------------------------------------------------------------
# 2. OpenCode V2 (opencode session list --format json + export)
# ---------------------------------------------------------------------------
run_opencode() (
	CDPATH='' cd -P -- "$repo_phys" >/dev/null && opencode session "$@"
)
if command -v opencode >/dev/null 2>&1; then
	if [[ "$has_jq" -eq 0 ]]; then
		partial opencode 'jq is required to check session list metadata'
	elif ! oc_raw="$(run_opencode list --format json 2>/dev/null)"; then
		partial opencode 'session list failed'
	elif ! oc_candidates="$(jq -sr --arg cur "${OPENCODE_SESSION_ID:-}" --argjson cutoff "$cutoff" '
			def to_epoch:
				if type == "number" then .
				elif type == "string" then (tonumber? // (sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601?) // null)
				else null
				end
				| if . == null then null
				  elif . >= 100000000000 then (. / 1000 | floor)
				  else floor end;
			if length == 1 and (.[0] | type) == "array" then .[0][]
			else error("expected a session array") end
			| select(type == "object")
			| (.id | strings) as $id
			| select($id != "" and $id != $cur and ($id | test("[[:cntrl:]]") | not))
			| ((.updated // (.time | objects | .updated) // .updatedAt) | to_epoch) as $ts
			| select($ts == null or $ts >= $cutoff)
			| (.directory | if type == "string" and index("\u0000") == null then . else "" end) as $dir
			| [$id, ($ts // "?"), $dir] | @tsv
		' <<< "$oc_raw" 2>/dev/null)"; then
		partial opencode 'could not read session list metadata'
	else
		while IFS=$'\t' read -r sid sts cwd; do
			[[ -n "$sid" ]] || continue
			printf -v cwd '%b' "$cwd"
			if ! workspace_matches opencode "$cwd"; then
				continue
			fi
			if ! [[ "$sts" =~ ^[0-9]+$ ]]; then
				partial opencode 'some sessions had no usable updated timestamp'
				continue
			fi
			printf -v sid '%b' "$sid"
			if [[ -n "$topic" ]]; then
				if ! oc_export="$(run_opencode export "$sid" 2>/dev/null)" || [[ -z "$oc_export" ]]; then
					partial opencode 'some session exports failed'
					continue
				fi
				matches_topic opencode <<< "$oc_export" || continue
			fi
			printf 'opencode\t%s\t%s\t%s\n' "$(fmt_ts "$sts")" "$sid" "$match_label" >> "$rows_file"
		done <<< "$oc_candidates"
	fi
fi

# ---------------------------------------------------------------------------
# 3. Codex CLI (~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl)
# Strict cwd metadata match BEFORE any topic scan to avoid cross-project leaks.
# ---------------------------------------------------------------------------
codex_home="${CODEX_HOME:-$HOME/.codex}"
codex_sessions="$codex_home/sessions"
codex_archived="$codex_home/archived_sessions"

if [[ -d "$codex_sessions" || -d "$codex_archived" ]]; then
	if [[ "$has_python3" -eq 1 ]]; then
		if ! python3 - "$codex_sessions" "$codex_archived" "$repo_phys" \
			"$cutoff" "$now" "$days" "$topic" "$match_label" "$notes_file" >> "$rows_file" 2>/dev/null <<'PY'
import datetime
import fnmatch
import itertools
import json
import os
import stat
import sys

sessions_dir, archived_dir, repo_phys, cutoff_s, now_s, days_s, topic, label, notes_file = sys.argv[1:]
cutoff = int(cutoff_s)
now = int(now_s)
days = int(days_s)
topic_lower = topic.lower()
start_dir = os.getcwd()
issues = set()

def canonical_dir(path):
    try:
        os.chdir(path)
        return os.getcwd()
    except (OSError, ValueError):
        return None
    finally:
        os.chdir(start_dir)


def extract_cwd(path):
    with open(path, "rb") as fh:
        for line in itertools.islice(fh, 30):
            try:
                record = json.loads(line)
            except (ValueError, RecursionError):
                continue
            if isinstance(record, dict) and record.get("type") == "session_meta":
                payload = record.get("payload")
                return payload.get("cwd") if isinstance(payload, dict) else None
    return None


def matches_topic(path: str) -> bool:
    if not topic_lower:
        return True
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                if topic_lower in line.lower():
                    return True
    except OSError:
        issues.add("some topic searches failed")
    return False


def collect_rollouts(directory):
    try:
        with os.scandir(directory) as entries:
            return [entry.path for entry in entries if fnmatch.fnmatchcase(entry.name, "rollout-*.jsonl")]
    except OSError:
        issues.add("could not list some transcript directories")
        return []


candidates = []
seen_dirs = set()

if os.path.isdir(sessions_dir):
    # Cover one extra day on each side for local vs UTC date boundaries.
    for offset in range(-1, days + 2):
        ts = now - offset * 86400
        for tz_dt in (
            datetime.datetime.fromtimestamp(ts, tz=datetime.timezone.utc),
            datetime.datetime.fromtimestamp(ts),
        ):
            rel = tz_dt.strftime("%Y/%m/%d")
            ddir = os.path.join(sessions_dir, rel)
            if ddir not in seen_dirs and os.path.isdir(ddir):
                seen_dirs.add(ddir)
                candidates.extend(collect_rollouts(ddir))

if os.path.isdir(archived_dir):
    candidates.extend(collect_rollouts(archived_dir))

seen_files = set()
for fpath in candidates:
    try:
        real = os.path.realpath(fpath)
        info = os.stat(fpath)
    except OSError:
        issues.add("could not read some transcript modification times")
        continue
    if real in seen_files or not stat.S_ISREG(info.st_mode):
        continue
    seen_files.add(real)
    mtime = int(info.st_mtime)
    if mtime < cutoff:
        continue
    try:
        cwd = extract_cwd(fpath)
    except OSError:
        cwd = None
    physical = canonical_dir(cwd) if isinstance(cwd, str) and cwd.startswith("/") else None
    if physical is None:
        issues.add("some candidates had missing or unverifiable cwd metadata")
        continue
    if physical != repo_phys:
        continue
    if not matches_topic(fpath):
        continue
    iso = datetime.datetime.fromtimestamp(mtime, tz=datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    print(f"codex\t{iso}\t{fpath}\t{label}")

with open(notes_file, "a", encoding="utf-8") as notes:
    for issue in issues:
        print(f"note: codex transcript lookup is partial: {issue}", file=notes)
PY
		then
			partial codex 'Python session lookup failed'
		fi
	elif [[ "$has_jq" -eq 1 ]]; then
		codex_dirs=()
		if [[ -d "$codex_sessions" ]]; then
			offset=-1
			max_offset=$((days + 1))
			while [[ "$offset" -le "$max_offset" ]]; do
				probe_ts=$((now - offset * 86400))
				for ymd in "$(fmt_ymd_utc "$probe_ts")" "$(fmt_ymd_local "$probe_ts")"; do
					if [[ -z "$ymd" ]]; then
						continue
					fi
					ddir="$codex_sessions/$ymd"
					if [[ ! -d "$ddir" ]]; then
						continue
					fi
					seen=0
					if [[ ${#codex_dirs[@]} -gt 0 ]]; then
						for existing in "${codex_dirs[@]}"; do
							if [[ "$existing" == "$ddir" ]]; then
								seen=1
								break
							fi
						done
					fi
					if [[ "$seen" -eq 0 ]]; then
						codex_dirs+=("$ddir")
					fi
				done
				offset=$((offset + 1))
			done
		fi
		if [[ -d "$codex_archived" ]]; then
			codex_dirs+=("$codex_archived")
		fi

		if [[ ${#codex_dirs[@]} -gt 0 ]]; then
			for ddir in "${codex_dirs[@]}"; do
				scan_jsonl_dir codex "$ddir" 'rollout-*.jsonl'
			done
		fi
	else
		partial codex 'python3 or jq is required to check cwd metadata'
	fi
fi

# ---------------------------------------------------------------------------
# 4. Antigravity (UUID-flat, often sandbox-blocked; note only, never scan)
# ---------------------------------------------------------------------------
ag_brain="${ANTIGRAVITY_BRAIN_DIR:-$HOME/.gemini/antigravity-cli/brain}"
ag_root="$(dirname "$ag_brain")"
ag_detected=0
if [[ -d "$ag_brain" || -e "$ag_brain" || -d "$ag_root" ]]; then
	ag_detected=1
else
	ag_probe="$(ls -d "$ag_brain" 2>&1 || true)"
	case "$ag_probe" in
	*"Operation not permitted"*|*"Permission denied"*)
		ag_detected=1
		;;
	esac
fi
if [[ "$ag_detected" -eq 1 ]]; then
	printf 'note: Antigravity transcripts (%s) are UUID-flat and not workspace-scanned; fall back to active conversation context or an explicit conversation ID.\n' "$ag_brain" >&2
fi

if [[ -s "$notes_file" ]]; then
	LC_ALL=C sort -u "$notes_file" >&2
fi

printf 'HARNESS\tUPDATED\tID_OR_PATH\tMATCH\n'
if [[ -s "$rows_file" ]]; then
	LC_ALL=C sort -t$'\t' -k2,2r -k1,1 -k3,3 "$rows_file"
fi
