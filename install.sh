#!/usr/bin/env bash
# Install skills from this repository into agent harness skill directories.
# Defaults globally to ~/.agents/skills (Codex, OpenCode, Antigravity) and
# ~/.claude/skills (Claude Code), with explicit opt-in flags for harness-specific
# global paths (--antigravity, --opencode, --all). Creates missing directories,
# tracks installed skills per target in a manifest so re-runs update installed
# skills and prune removed ones, and never modifies skills owned by other repos.
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly SCRIPT_DIR
readonly SKILLS_DIR="$SCRIPT_DIR/skills"
readonly MANIFEST_NAME=".dev-skills-manifest"
readonly LOCK_NAME=".dev-skills-lock"
readonly AWS_SAP_SKILLS=(ansible-ops aws-ssm cdk-govcloud sap-govcloud)

readonly AGENTS_GLOBAL_DIR="$HOME/.agents/skills"
readonly CLAUDE_GLOBAL_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
readonly ANTIGRAVITY_GLOBAL_DIR="$HOME/.gemini/config/skills"
readonly OPENCODE_GLOBAL_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills"

active_lock=""
active_lock_id=""
active_txn=""
active_txn_id=""
lock_changing=false
signal_status=0
manifest_move_src=""
changed_dests=()
changed_sources=()
changed_stage_ids=()

path_identity() {
  stat "$stat_format" '%d:%i' -- "$1" 2>/dev/null
}

has_identity() {
  local actual
  actual="$(path_identity "$1")" && [[ "$actual" == "$2" ]]
}

check_transaction() {
  if ! has_identity "$active_lock" "$active_lock_id" ||
     { [[ -n "$active_txn" ]] && ! has_identity "$active_txn" "$active_txn_id"; }; then
    printf 'error: installer lock or transaction directory changed; recovery incomplete: %s\n' "$active_lock" >&2
    return 1
  fi
}

# Defer exit until we know whether the lock was acquired or removed.
handle_signal() {
  if [[ "$lock_changing" == true ]]; then
    signal_status="$1"
  else
    exit "$1"
  fi
}

release_target() {
  [[ -n "$active_lock" ]] || return 0
  local status=0
  lock_changing=true
  (
    trap '' HUP INT TERM
    check_transaction || exit 1
    if [[ -n "$active_txn" ]]; then
      rm -rf -- "$active_txn" || exit
      active_txn=""
      check_transaction || exit 1
    fi
    rmdir -- "$active_lock"
  ) || status=$?
  active_lock=""
  lock_changing=false
  if [[ "$signal_status" -ne 0 ]]; then
    exit "$signal_status"
  fi
  return "$status"
}

cleanup() {
  trap '' HUP INT TERM
  [[ -n "$active_lock" ]] || return 0
  check_transaction || return 1

  # The manifest rename commits the target even if we were interrupted after it.
  if [[ -z "$manifest_move_src" || -e "$manifest_move_src" || -L "$manifest_move_src" ]]; then
    local i dest src stage backup failed=false
    for ((i=${#changed_dests[@]} - 1; i >= 0; i--)); do
      dest="${changed_dests[i]}"
      src="${changed_sources[i]}"
      stage="$active_txn/.dev-skills-stage.$i"
      backup="$active_txn/.dev-skills-backup.$i/old"
      # A missing stage means its publish rename already ran.
      if [[ -n "$src" && ! -e "$stage" && ! -L "$stage" && ( -e "$dest" || -L "$dest" ) ]]; then
        if ! published_entry_matches "$src" "$dest" "${changed_stage_ids[i]}"; then
          printf 'error: published skill changed; leaving in place: %s\n' "$dest" >&2
          failed=true
          continue
        fi
        check_transaction || return 1
        mv -- "$dest" "$stage" || failed=true
      fi
      if [[ -e "$backup" || -L "$backup" ]]; then
        check_transaction || return 1
        if [[ -e "$dest" || -L "$dest" ]] || ! mv -- "$backup" "$dest"; then
          failed=true
        fi
      fi
    done
    if [[ "$failed" == true ]]; then
      printf '%s\n' "error: rollback incomplete; recovery files kept in $active_lock" >&2
      return 1
    fi
  fi
  release_target
}
trap 'cleanup || true' EXIT
trap 'handle_signal 129' HUP
trap 'handle_signal 130' INT
trap 'handle_signal 143' TERM

is_aws_sap_skill() {
  local name="$1"
  local s
  for s in "${AWS_SAP_SKILLS[@]}"; do
    if [[ "$s" == "$name" ]]; then
      return 0
    fi
  done
  return 1
}

usage() {
  local total_count=0 core_count=0 aws_sap_count=0
  local skill_path skill_name
  if [[ -d "$SKILLS_DIR" ]]; then
    for skill_path in "$SKILLS_DIR"/*/; do
      [[ -f "${skill_path}SKILL.md" ]] || continue
      skill_path="${skill_path%/}"
      skill_name="$(basename -- "$skill_path")"
      total_count=$((total_count + 1))
      if is_aws_sap_skill "$skill_name"; then
        aws_sap_count=$((aws_sap_count + 1))
      else
        core_count=$((core_count + 1))
      fi
    done
  fi

  local aws_sap_list="" s
  for s in "${AWS_SAP_SKILLS[@]}"; do
    if [[ -z "$aws_sap_list" ]]; then
      aws_sap_list="$s"
    else
      aws_sap_list="${aws_sap_list}, $s"
    fi
  done

  cat <<EOF
Usage: ./install.sh [options]

Installs skills in ./skills/ into your agent harness skill directories.
Creates missing target directories automatically. Tracks installed skills in a
per-target .dev-skills-manifest so re-running after repo updates overwrites and
updates what this repo installed (and prunes removed skills) without touching
skills from other repositories.

Default global targets (when no target flag is given):
  ~/.agents/skills           Shared Agent Skills path (Codex, OpenCode, Antigravity)
  ~/.claude/skills           Claude Code (respects \$CLAUDE_CONFIG_DIR)

Optional harness-specific global paths (explicit opt-in):
  ~/.gemini/config/skills    Antigravity global config (--antigravity or --all)
  ~/.config/opencode/skills  OpenCode global config (respects \$XDG_CONFIG_HOME; --opencode or --all)

Target flags (repeatable):
  --agents           ~/.agents/skills (or <dir>/.agents/skills with --project)
  --codex            Alias for --agents
  --claude           ~/.claude/skills (or <dir>/.claude/skills with --project)
  --antigravity      ~/.gemini/config/skills (or <dir>/.agents/skills with --project)
  --opencode         ~/.config/opencode/skills (or <dir>/.opencode/skills with --project)
  --all              All four global paths (or .agents, .claude, .opencode with --project)
  --project <dir>    Install project-locally into <dir>/.agents/skills and
                     <dir>/.claude/skills by default (or selected target flags)

Install mode flags:
  --copy             Copy skill directories into each target (default)
  --symlink          Symlink skill directories instead of copying

Behavior flags:
  --profile <name>   Skill set:
                       all     (default, all ${total_count} skills; syncs all minus --exclude)
                       core    (${core_count} skills; syncs core minus --exclude and prunes
                               previously managed aws-sap skills)
                       aws-sap (${aws_sap_count} skills: ${aws_sap_list};
                               adds/updates them without pruning existing managed core
                               skills, keeping the union in .dev-skills-manifest)
  --exclude <skill>  Skip <skill> and remove it if previously installed (repeatable)
  --uninstall        Remove skills installed by this repo from selected target(s)
                     (with --profile or --exclude, removes only matching managed
                     skills and updates .dev-skills-manifest for remaining skills)
  --force            Overwrite unmanaged files/dirs/symlinks at colliding skill
                     names, and force re-copy even when contents are unchanged
  --dry-run          Print actions without modifying the filesystem
  -h, --help         Show this help
EOF
}

targets=()
excludes=()
managed_skills=()
profile="all"
profile_explicit=false
mode="copy"
project_dir=""
use_claude=false
use_agents=false
use_antigravity=false
use_opencode=false
uninstall=false
force=false
dry_run=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --claude) use_claude=true; shift ;;
    --agents|--codex) use_agents=true; shift ;;
    --antigravity) use_antigravity=true; shift ;;
    --opencode) use_opencode=true; shift ;;
    --all)
      use_agents=true
      use_claude=true
      use_antigravity=true
      use_opencode=true
      shift
      ;;
    --project)
      if [[ $# -lt 2 || -z "$2" ]]; then
        printf '%s\n' "error: --project requires a directory" >&2
        exit 2
      fi
      if [[ "$2" == -* ]]; then
        printf '%s\n' "error: --project requires a directory, got option '$2'" >&2
        exit 2
      fi
      project_dir="$2"
      shift 2
      ;;
    --copy) mode="copy"; shift ;;
    --symlink) mode="symlink"; shift ;;
    --profile)
      if [[ $# -lt 2 || -z "$2" || "$2" == -* ]]; then
        printf '%s\n' "error: --profile requires a name (all, core, or aws-sap)" >&2
        exit 2
      fi
      case "$2" in
        all|core|aws-sap)
          profile="$2"
          profile_explicit=true
          ;;
        *) printf '%s\n' "error: unknown profile '$2' (expected: all, core, or aws-sap)" >&2; exit 2 ;;
      esac
      shift 2
      ;;
    --exclude)
      if [[ $# -lt 2 || -z "$2" ]]; then
        printf '%s\n' "error: --exclude requires a skill name" >&2
        exit 2
      fi
      if [[ "$2" == -* ]]; then
        printf '%s\n' "error: --exclude requires a skill name, got option '$2'" >&2
        exit 2
      fi
      excludes+=("$2")
      shift 2
      ;;
    --uninstall) uninstall=true; shift ;;
    --force) force=true; shift ;;
    --dry-run) dry_run=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf '%s\n' "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

add_target() {
  local candidate="$1"
  if [[ ${#targets[@]} -gt 0 ]]; then
    local existing
    for existing in "${targets[@]}"; do
      if [[ "$existing" == "$candidate" ]]; then
        return 0
      fi
    done
  fi
  targets+=("$candidate")
}

if [[ -n "$project_dir" ]]; then
  while [[ "$project_dir" != "/" && "$project_dir" == */ ]]; do
    project_dir="${project_dir%/}"
  done
  if [[ "$use_agents" == false && "$use_claude" == false && "$use_antigravity" == false && "$use_opencode" == false ]]; then
    add_target "$project_dir/.agents/skills"
    add_target "$project_dir/.claude/skills"
  else
    [[ "$use_agents" == true || "$use_antigravity" == true ]] && add_target "$project_dir/.agents/skills"
    [[ "$use_claude" == true ]] && add_target "$project_dir/.claude/skills"
    [[ "$use_opencode" == true ]] && add_target "$project_dir/.opencode/skills"
  fi
  if [[ "$uninstall" == false && ${#targets[@]} -eq 3 ]]; then
    printf '%s\n' "warn: --project with all three targets (.agents/skills, .claude/skills, .opencode/skills) triples SKILL.md copies; .agents/skills + .claude/skills already cover Claude Code, Codex, OpenCode, and Antigravity" >&2
  fi
else
  if [[ "$use_agents" == false && "$use_claude" == false && "$use_antigravity" == false && "$use_opencode" == false ]]; then
    use_agents=true
    use_claude=true
  fi
  [[ "$use_agents" == true ]] && add_target "$AGENTS_GLOBAL_DIR"
  [[ "$use_claude" == true ]] && add_target "$CLAUDE_GLOBAL_DIR"
  [[ "$use_antigravity" == true ]] && add_target "$ANTIGRAVITY_GLOBAL_DIR"
  [[ "$use_opencode" == true ]] && add_target "$OPENCODE_GLOBAL_DIR"
fi

if [[ ! -d "$SKILLS_DIR" ]]; then
  printf '%s\n' "error: skills directory not found: $SKILLS_DIR" >&2
  exit 1
fi

run_cmd() {
  if [[ "$dry_run" == true ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

in_profile() {
  local name="$1"
  case "$profile" in
    all) return 0 ;;
    core) ! is_aws_sap_skill "$name" ;;
    aws-sap) is_aws_sap_skill "$name" ;;
  esac
}

is_explicitly_excluded() {
  local name="$1"
  if [[ ${#excludes[@]} -eq 0 ]]; then
    return 1
  fi
  local ex
  for ex in "${excludes[@]}"; do
    if [[ "$ex" == "$name" ]]; then
      return 0
    fi
  done
  return 1
}

should_prune_skill() {
  local name="$1"
  if [[ ! -f "$SKILLS_DIR/$name/SKILL.md" ]]; then
    return 0
  fi
  if is_explicitly_excluded "$name"; then
    return 0
  fi
  if [[ "$profile" == "core" ]] && is_aws_sap_skill "$name"; then
    return 0
  fi
  return 1
}

should_remove_on_uninstall() {
  local name="$1"
  if is_explicitly_excluded "$name"; then
    return 1
  fi
  if [[ "$profile_explicit" == true ]] && ! in_profile "$name"; then
    return 1
  fi
  return 0
}

load_manifest() {
  local manifest_file="$1"
  managed_skills=()
  [[ -f "$manifest_file" ]] || return 0
  local line
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    if [[ "$line" == */* || "$line" == "." || "$line" == ".." ||
          "$line" == "$MANIFEST_NAME" || "$line" == "$LOCK_NAME" ]]; then
      continue
    fi
    managed_skills+=("$line")
  done < "$manifest_file"
}

begin_target() {
  local target_dir="$1"
  local manifest_file="$target_dir/$MANIFEST_NAME"
  if [[ "$dry_run" == false ]]; then
    local lock_dir="$target_dir/$LOCK_NAME" txn_info
    changed_dests=()
    changed_sources=()
    changed_stage_ids=()
    manifest_move_src=""
    active_txn=""
    active_txn_id=""
    # shortcut: SIGKILL can leave the lock; automatic recovery would need a durable journal.
    lock_changing=true
    if active_lock_id="$(
      trap '' HUP INT TERM
      mkdir -m 700 -- "$lock_dir" && path_identity "$lock_dir"
    )" 2>/dev/null; then
      active_lock="$lock_dir"
      txn_info="$(
        trap '' HUP INT TERM
        check_transaction || exit 1
        local created
        created="$(mktemp -d "$lock_dir/.dev-skills-txn.XXXXXX")" || exit
        printf '%s\n' "$created"
        path_identity "$created"
      )"
      active_txn="${txn_info%$'\n'*}"
      active_txn_id="${txn_info##*$'\n'}"
    fi
    lock_changing=false
    if [[ "$signal_status" -ne 0 ]]; then
      exit "$signal_status"
    fi
    if [[ -z "$active_lock" ]]; then
      printf '%s\n' "error: cannot acquire installer lock: $lock_dir" >&2
      return 1
    fi
    check_transaction
  fi
  if [[ ( -e "$manifest_file" || -L "$manifest_file" ) && ! -f "$manifest_file" ]]; then
    printf '%s\n' "error: manifest path exists and is not a regular file: $manifest_file" >&2
    return 1
  fi
  load_manifest "$manifest_file"
}

is_managed_skill() {
  local name="$1"
  if [[ ${#managed_skills[@]} -eq 0 ]]; then
    return 1
  fi
  local m
  for m in "${managed_skills[@]}"; do
    if [[ "$m" == "$name" ]]; then
      return 0
    fi
  done
  return 1
}

is_repo_symlink() {
  local entry="$1"
  [[ -L "$entry" ]] || return 1
  local link_target
  link_target="$(readlink "$entry")"
  case "$link_target" in
    "$SKILLS_DIR"/*) return 0 ;;
    *) return 1 ;;
  esac
}

is_owned_entry() {
  local target_dir="$1"
  local name="$2"
  is_managed_skill "$name" || is_repo_symlink "$target_dir/$name"
}

dirs_equal() {
  local src="$1"
  local dst="$2"
  diff -rq "$src" "$dst" >/dev/null 2>&1 || return 1
  local f rel
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    if [[ -x "$f" && ! -x "$dst/$rel" ]] || [[ ! -x "$f" && -x "$dst/$rel" ]]; then
      return 1
    fi
  done < <(find "$src" -type f -print0)
  return 0
}

published_entry_matches() {
  local src="$1" dest="$2" stage_id="$3"
  has_identity "$dest" "$stage_id" || return 1
  if [[ "$mode" == "copy" ]]; then
    [[ -d "$dest" && ! -L "$dest" ]] && dirs_equal "$src" "$dest" || return 1
  else
    [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]] || return 1
  fi
  has_identity "$dest" "$stage_id"
}

write_manifest() {
  local target_dir="$1"
  shift
  local manifest_file="$target_dir/$MANIFEST_NAME"

  if [[ $# -eq 0 ]]; then
    if [[ -f "$manifest_file" ]]; then
      if [[ "$dry_run" == true ]]; then
        run_cmd rm -f -- "$manifest_file"
      else
        check_transaction
        manifest_move_src="$manifest_file"
        mv -- "$manifest_move_src" "$active_txn/.dev-skills-manifest.old"
      fi
    fi
    return 0
  fi

  if [[ "$dry_run" == true ]]; then
    printf '[dry-run] update manifest %q (%d skills)\n' "$manifest_file" "$#"
    return 0
  fi

  local tmp_manifest
  check_transaction
  tmp_manifest="$(mktemp "$active_txn/.dev-skills-manifest.XXXXXX")"
  {
    printf '%s\n' "# Managed by dev-skills install.sh"
    printf '%s\n' "$@" | LC_ALL=C sort -u
  } > "$tmp_manifest"
  check_transaction
  manifest_move_src="$tmp_manifest"
  mv -- "$manifest_move_src" "$manifest_file"
}

warn_unknown_excludes() {
  [[ ${#excludes[@]} -gt 0 ]] || return 0
  local ex target_dir found w already_warned
  local warned=()
  for ex in "${excludes[@]}"; do
    already_warned=false
    if [[ ${#warned[@]} -gt 0 ]]; then
      for w in "${warned[@]}"; do
        if [[ "$w" == "$ex" ]]; then
          already_warned=true
          break
        fi
      done
    fi
    [[ "$already_warned" == true ]] && continue

    if [[ -f "$SKILLS_DIR/$ex/SKILL.md" ]]; then
      continue
    fi

    found=false
    for target_dir in "${targets[@]}"; do
      if load_manifest "$target_dir/$MANIFEST_NAME" 2>/dev/null && is_managed_skill "$ex"; then
        found=true
        break
      fi
    done

    if [[ "$found" == false ]]; then
      printf '%s\n' "warn: unknown skill in --exclude: $ex" >&2
      warned+=("$ex")
    fi
  done
  managed_skills=()
}

change_entry() {
  local dest="$1" src="${2:-}"
  if [[ "$dry_run" == true ]]; then
    run_cmd rm -rf -- "$dest"
    return
  fi

  local i="${#changed_dests[@]}" stage_id=""
  local stage="$active_txn/.dev-skills-stage.$i" backup="$active_txn/.dev-skills-backup.$i"
  check_transaction
  if [[ -n "$src" ]]; then
    stage_id="$(path_identity "$stage")"
  fi
  changed_sources+=("$src")
  changed_stage_ids+=("$stage_id")
  changed_dests+=("$dest")
  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -- "$backup"
    check_transaction
    mv -- "$dest" "$backup/old"
  fi
  if [[ -n "$src" ]]; then
    check_transaction
    mv -- "$stage" "$dest"
  fi
}

install_copy_entry() {
  local src="$1"
  local dest="$2"

  if [[ "$dry_run" == true ]]; then
    if [[ -e "$dest" || -L "$dest" ]]; then
      printf '[dry-run] replace %q with copy of %q\n' "$dest" "$src"
    else
      printf '[dry-run] copy %q -> %q\n' "$src" "$dest"
    fi
    return 0
  fi

  local stage="$active_txn/.dev-skills-stage.${#changed_dests[@]}"
  check_transaction
  mkdir -m 700 -- "$stage"
  cp -Rp -- "$src/." "$stage/"
  change_entry "$dest" "$src"
}

install_symlink_entry() {
  local src="$1"
  local dest="$2"

  if [[ "$dry_run" == true ]]; then
    if [[ -L "$dest" || ! -e "$dest" ]]; then
      run_cmd ln -sfn -- "$src" "$dest"
    else
      printf '[dry-run] replace %q with symlink -> %q\n' "$dest" "$src"
    fi
    return 0
  fi

  local stage="$active_txn/.dev-skills-stage.${#changed_dests[@]}"
  check_transaction
  ln -s -- "$src" "$stage"
  change_entry "$dest" "$src"
}

install_to_target() {
  local target_dir="$1"
  local installed=0
  local updated=0
  local unchanged=0
  local skipped=0
  local pruned=0
  local next_managed=()

  if [[ ( -e "$target_dir" || -L "$target_dir" ) && ! -d "$target_dir" ]]; then
    printf '%s\n' "error: target path exists and is not a directory: $target_dir" >&2
    return 1
  fi

  if [[ ! -d "$target_dir" ]]; then
    run_cmd mkdir -p -- "$target_dir"
  fi

  begin_target "$target_dir"

  # Prune previously installed skills that were removed, renamed, excluded, or
  # dropped by --profile core. Preserve managed skills outside an additive
  # --profile aws-sap sync so .dev-skills-manifest tracks the union.
  if [[ ${#managed_skills[@]} -gt 0 ]]; then
    local old_name old_entry
    for old_name in "${managed_skills[@]}"; do
      old_entry="$target_dir/$old_name"
      if should_prune_skill "$old_name"; then
        if [[ -e "$old_entry" || -L "$old_entry" ]]; then
          change_entry "$old_entry"
          pruned=$((pruned + 1))
        fi
      elif ! in_profile "$old_name"; then
        if [[ -e "$old_entry" || -L "$old_entry" ]]; then
          next_managed+=("$old_name")
        fi
      fi
    done
  fi

  # Also prune legacy pre-manifest symlinks pointing into this repo.
  if [[ -d "$target_dir" ]]; then
    local entry entry_name link_target
    for entry in "$target_dir"/*; do
      is_repo_symlink "$entry" || continue
      entry_name="$(basename -- "$entry")"
      is_managed_skill "$entry_name" && continue
      link_target="$(readlink "$entry")"
      if [[ ! -f "${link_target}/SKILL.md" ]] || should_prune_skill "$entry_name"; then
        change_entry "$entry"
        pruned=$((pruned + 1))
      fi
    done
  fi

  local skill_path skill_name dest current_target
  for skill_path in "$SKILLS_DIR"/*/; do
    [[ -f "${skill_path}SKILL.md" ]] || continue
    skill_path="${skill_path%/}"
    skill_name="$(basename -- "$skill_path")"
    if ! in_profile "$skill_name" || is_explicitly_excluded "$skill_name"; then
      continue
    fi
    dest="$target_dir/$skill_name"

    if [[ "$mode" == "copy" ]]; then
      if [[ ! -e "$dest" && ! -L "$dest" ]]; then
        install_copy_entry "$skill_path" "$dest"
        installed=$((installed + 1))
        next_managed+=("$skill_name")
      elif is_owned_entry "$target_dir" "$skill_name" || [[ "$force" == true ]]; then
        if [[ -d "$dest" && ! -L "$dest" && "$force" == false ]] && dirs_equal "$skill_path" "$dest"; then
          unchanged=$((unchanged + 1))
        else
          install_copy_entry "$skill_path" "$dest"
          updated=$((updated + 1))
        fi
        next_managed+=("$skill_name")
      else
        printf '%s\n' "skip (unmanaged path exists, pass --force to overwrite): $dest" >&2
        skipped=$((skipped + 1))
      fi
    else
      if [[ ! -e "$dest" && ! -L "$dest" ]]; then
        install_symlink_entry "$skill_path" "$dest"
        installed=$((installed + 1))
        next_managed+=("$skill_name")
      elif [[ -L "$dest" ]]; then
        current_target="$(readlink "$dest")"
        if [[ "$current_target" == "$skill_path" ]]; then
          unchanged=$((unchanged + 1))
          next_managed+=("$skill_name")
        elif is_owned_entry "$target_dir" "$skill_name" || [[ "$force" == true ]]; then
          install_symlink_entry "$skill_path" "$dest"
          updated=$((updated + 1))
          next_managed+=("$skill_name")
        else
          printf '%s\n' "skip (unmanaged symlink points elsewhere, pass --force to overwrite): $dest -> $current_target" >&2
          skipped=$((skipped + 1))
        fi
      elif is_owned_entry "$target_dir" "$skill_name" || [[ "$force" == true ]]; then
        install_symlink_entry "$skill_path" "$dest"
        updated=$((updated + 1))
        next_managed+=("$skill_name")
      else
        printf '%s\n' "skip (unmanaged file or directory exists, pass --force to overwrite): $dest" >&2
        skipped=$((skipped + 1))
      fi
    fi
  done

  if [[ ${#next_managed[@]} -gt 0 ]]; then
    write_manifest "$target_dir" "${next_managed[@]}"
  else
    write_manifest "$target_dir"
  fi

  printf '%s\n' "$target_dir (mode=$mode profile=$profile): installed=$installed updated=$updated unchanged=$unchanged pruned=$pruned skipped=$skipped"
}

uninstall_from_target() {
  local target_dir="$1"
  local removed=0
  local remaining_managed=()

  if [[ ! -d "$target_dir" ]]; then
    printf '%s\n' "$target_dir: not found (nothing to remove)"
    return 0
  fi

  begin_target "$target_dir"

  local name entry entry_name

  if [[ ${#managed_skills[@]} -gt 0 ]]; then
    for name in "${managed_skills[@]}"; do
      entry="$target_dir/$name"
      if should_remove_on_uninstall "$name"; then
        if [[ -e "$entry" || -L "$entry" ]]; then
          change_entry "$entry"
          removed=$((removed + 1))
        fi
      elif [[ -e "$entry" || -L "$entry" ]]; then
        remaining_managed+=("$name")
      fi
    done
  fi

  for entry in "$target_dir"/*; do
    is_repo_symlink "$entry" || continue
    entry_name="$(basename -- "$entry")"
    is_managed_skill "$entry_name" && continue
    should_remove_on_uninstall "$entry_name" || continue
    change_entry "$entry"
    removed=$((removed + 1))
  done

  if [[ "$profile_explicit" == false && ${#excludes[@]} -eq 0 ]]; then
    write_manifest "$target_dir"
    printf '%s\n' "$target_dir: removed=$removed"
  else
    if [[ ${#remaining_managed[@]} -gt 0 ]]; then
      write_manifest "$target_dir" "${remaining_managed[@]}"
    else
      write_manifest "$target_dir"
    fi
    printf '%s\n' "$target_dir (profile=$profile): removed=$removed kept=${#remaining_managed[@]}"
  fi
}

stat_format=-f
if [[ "$dry_run" == false ]] && stat -c '%d:%i' -- "$SCRIPT_DIR" >/dev/null 2>&1; then
  stat_format=-c
fi

warn_unknown_excludes

for target_dir in "${targets[@]}"; do
  if [[ "$uninstall" == true ]]; then
    uninstall_from_target "$target_dir"
  else
    install_to_target "$target_dir"
  fi
  release_target
done
