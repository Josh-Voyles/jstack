#!/usr/bin/env bash
# Symlink skills from this repository into Claude Code, Antigravity, OpenCode,
# and Codex skill directories. Idempotent; never deletes real directories or
# skills owned by other repos.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SKILLS_DIR="$SCRIPT_DIR/skills"

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Symlinks each skill in ./skills/ into your agent harness skill directories.

Default targets (when no target flag is given):
  ~/.agents/skills   Shared Agent Skills path (Antigravity, OpenCode, Codex)
  ~/.claude/skills   Claude Code

Target flags (repeatable):
  --agents           ~/.agents/skills (Antigravity, OpenCode, Codex)
  --claude           ~/.claude/skills (Claude Code)
  --antigravity      ~/.gemini/config/skills (Antigravity global config)
  --opencode         ~/.config/opencode/skills (OpenCode global config)
  --codex            Alias for --agents (~/.agents/skills)
  --all              All four global paths above
  --project <dir>    Install into <dir>/.agents/skills (or <dir>/.claude/skills
                     if combined with --claude)

Behavior flags:
  --exclude <skill>  Skip linking <skill> and prune its symlink if present (repeatable)
  --uninstall        Remove symlinks in the selected target(s) pointing into this repo
  --force            Replace existing symlinks pointing elsewhere (never overwrites real dirs)
  --dry-run          Print actions without modifying the filesystem
  -h, --help         Show this help
EOF
}

targets=()
excludes=()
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
      [[ $# -ge 2 ]] || { echo "error: --project requires a directory" >&2; exit 2; }
      project_dir="$2"
      shift 2
      ;;
    --exclude)
      [[ $# -ge 2 ]] || { echo "error: --exclude requires a skill name" >&2; exit 2; }
      excludes+=("$2")
      shift 2
      ;;
    --uninstall) uninstall=true; shift ;;
    --force) force=true; shift ;;
    --dry-run) dry_run=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -n "$project_dir" ]]; then
  if [[ "$use_claude" == true ]]; then
    targets+=("$project_dir/.claude/skills")
  fi
  if [[ "$use_agents" == true || "$use_claude" == false ]]; then
    targets+=("$project_dir/.agents/skills")
  fi
else
  if [[ "$use_agents" == false && "$use_claude" == false && "$use_antigravity" == false && "$use_opencode" == false ]]; then
    use_agents=true
    use_claude=true
  fi
  [[ "$use_agents" == true ]] && targets+=("$HOME/.agents/skills")
  [[ "$use_claude" == true ]] && targets+=("$HOME/.claude/skills")
  [[ "$use_antigravity" == true ]] && targets+=("$HOME/.gemini/config/skills")
  [[ "$use_opencode" == true ]] && targets+=("$HOME/.config/opencode/skills")
fi

if [[ ! -d "$SKILLS_DIR" ]]; then
  echo "error: skills directory not found: $SKILLS_DIR" >&2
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

is_excluded() {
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

install_to_target() {
  local target_dir="$1"
  local linked=0
  local unchanged=0
  local skipped=0
  local pruned=0

  if [[ ! -d "$target_dir" ]]; then
    run_cmd mkdir -p "$target_dir"
  fi

  # Prune symlinks into this repo whose skill was removed, moved, or excluded.
  if [[ -d "$target_dir" ]]; then
    for entry in "$target_dir"/*; do
      [[ -L "$entry" ]] || continue
      local link_target
      link_target="$(readlink "$entry")"
      case "$link_target" in
        "$SKILLS_DIR"/*)
          local entry_name
          entry_name="$(basename "$entry")"
          if [[ ! -f "${link_target}/SKILL.md" ]] || is_excluded "$entry_name"; then
            run_cmd rm "$entry"
            pruned=$((pruned + 1))
          fi
          ;;
      esac
    done
  fi

  for skill_path in "$SKILLS_DIR"/*/; do
    [[ -f "${skill_path}SKILL.md" ]] || continue
    skill_path="${skill_path%/}"
    local skill_name
    skill_name="$(basename "$skill_path")"
    if is_excluded "$skill_name"; then
      continue
    fi
    local dest="$target_dir/$skill_name"

    if [[ -L "$dest" ]]; then
      local current_target
      current_target="$(readlink "$dest")"
      if [[ "$current_target" == "$skill_path" ]]; then
        unchanged=$((unchanged + 1))
        continue
      elif [[ "$force" == true ]]; then
        run_cmd ln -sfn "$skill_path" "$dest"
        linked=$((linked + 1))
      else
        echo "skip (points elsewhere, pass --force to replace): $dest -> $current_target" >&2
        skipped=$((skipped + 1))
      fi
    elif [[ -e "$dest" ]]; then
      echo "skip (real file or directory exists): $dest" >&2
      skipped=$((skipped + 1))
    else
      run_cmd ln -s "$skill_path" "$dest"
      linked=$((linked + 1))
    fi
  done

  echo "$target_dir: linked=$linked unchanged=$unchanged pruned=$pruned skipped=$skipped"
}

uninstall_from_target() {
  local target_dir="$1"
  local removed=0

  if [[ ! -d "$target_dir" ]]; then
    echo "$target_dir: not found (nothing to remove)"
    return
  fi

  for entry in "$target_dir"/*; do
    [[ -L "$entry" ]] || continue
    local link_target
    link_target="$(readlink "$entry")"
    case "$link_target" in
      "$SKILLS_DIR"/*)
        run_cmd rm "$entry"
        removed=$((removed + 1))
        ;;
    esac
  done

  echo "$target_dir: removed=$removed"
}

for target_dir in "${targets[@]}"; do
  if [[ "$uninstall" == true ]]; then
    uninstall_from_target "$target_dir"
  else
    install_to_target "$target_dir"
  fi
done
