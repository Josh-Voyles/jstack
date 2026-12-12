#!/usr/bin/env bash
# Structural validator for the dev-skills repository.
# Checks skill frontmatter, markdown links and anchors, playbook/principle/skill
# index parity, executable script permissions, shell syntax/shellcheck, and
# stale upstream references. Pass --strict to also enforce AWS region fallback,
# CDK offline/read-only flags, and em-dash hygiene checks.
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
readonly SCRIPT_DIR REPO_ROOT

strict=false

usage() {
  cat <<'EOF'
Usage: ./scripts/validate-repo.sh [--strict] [-h|--help]

Runs fast structural checks across the repository:
  1. Executable permissions on install.sh, scripts/validate-repo.sh, and skill scripts
  2. bash -n and shellcheck (when installed) on all .sh files
  3. Valid YAML frontmatter in skills/*/SKILL.md (name matches dir, non-empty description)
  4. Relative markdown links and #anchors across README.md, docs/, and skills/
  5. Exact index parity for playbooks, principles, and skills across disk,
     skills/dev-mode/SKILL.md, and README.md
  6. Zero stale references to deleted upstream items

Options:
  --strict   Also check:
             (a) zero bare 'aws configure get region' without '|| true' fallback
             (b) CDK offline synth uses '--no-lookups'; read-only diff uses '--method=template'
             (c) zero em dashes outside fenced code blocks in prose-hygiene targets
  -h, --help Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --strict) strict=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *)
      printf '%s\n' "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  printf '%s\n' "error: python3 is required to run validate-repo.sh" >&2
  exit 1
fi

failures=0
total_checks=6
if [[ "$strict" == true ]]; then
  total_checks=7
fi

# ---------------------------------------------------------------------------
# Check 1: Executable permissions on expected scripts
# ---------------------------------------------------------------------------
exec_targets=(
  "$REPO_ROOT/install.sh"
  "$REPO_ROOT/scripts/validate-repo.sh"
)
dev_mode_scripts=("$REPO_ROOT/skills/dev-mode/scripts"/*.sh)
paper_trail_scripts=("$REPO_ROOT/skills/paper-trail/scripts"/*.sh)

exec_errors=()
if [[ ${#dev_mode_scripts[@]} -eq 0 ]]; then
  exec_errors+=("skills/dev-mode/scripts/*.sh: no scripts found")
else
  exec_targets+=("${dev_mode_scripts[@]}")
fi
if [[ ${#paper_trail_scripts[@]} -eq 0 ]]; then
  exec_errors+=("skills/paper-trail/scripts/*.sh: no scripts found")
else
  exec_targets+=("${paper_trail_scripts[@]}")
fi

for script_path in "${exec_targets[@]}"; do
  rel="${script_path#"$REPO_ROOT"/}"
  if [[ ! -f "$script_path" ]]; then
    exec_errors+=("$rel: missing file")
  elif [[ ! -x "$script_path" ]]; then
    exec_errors+=("$rel: not executable (missing +x)")
  fi
done

if [[ ${#exec_errors[@]} -gt 0 ]]; then
  failures=$((failures + 1))
  printf 'FAIL [1/%d] executable permissions (%d issue(s))\n' "$total_checks" "${#exec_errors[@]}"
  for err in "${exec_errors[@]}"; do
    printf '  - %s\n' "$err"
  done
else
  printf 'PASS [1/%d] executable permissions (%d scripts)\n' "$total_checks" "${#exec_targets[@]}"
fi

# ---------------------------------------------------------------------------
# Check 2: bash -n and shellcheck (if installed) on all .sh files
# ---------------------------------------------------------------------------
sh_files=()
if [[ -f "$REPO_ROOT/install.sh" ]]; then
  sh_files+=("$REPO_ROOT/install.sh")
fi
while IFS= read -r -d '' f; do
  sh_files+=("$f")
done < <(find "$REPO_ROOT/scripts" "$REPO_ROOT/skills" -type f -name '*.sh' -print0 2>/dev/null)

shell_errors=()
sc_status="ok"
if [[ ${#sh_files[@]} -eq 0 ]]; then
  shell_errors+=("no .sh files found")
else
  for f in "${sh_files[@]}"; do
    if ! err_out="$(bash -n "$f" 2>&1)"; then
      shell_errors+=("bash -n ${f#"$REPO_ROOT"/}: $err_out")
    fi
  done

  if command -v shellcheck >/dev/null 2>&1; then
    sc_status="shellcheck"
    if ! sc_out="$(shellcheck -x "${sh_files[@]}" 2>&1)"; then
      shell_errors+=("shellcheck failed:")
      while IFS= read -r line; do
        shell_errors+=("$line")
      done <<< "$sc_out"
    fi
  else
    sc_status="shellcheck skipped (not installed)"
  fi
fi

if [[ ${#shell_errors[@]} -gt 0 ]]; then
  failures=$((failures + 1))
  printf 'FAIL [2/%d] shell syntax and lint (%d issue(s))\n' "$total_checks" "${#shell_errors[@]}"
  for err in "${shell_errors[@]}"; do
    printf '  - %s\n' "$err"
  done
else
  printf 'PASS [2/%d] shell syntax and lint (%d scripts, bash -n + %s)\n' "$total_checks" "${#sh_files[@]}" "$sc_status"
fi

# Checks 3-6 (and 7 under --strict) in a single Python pass for speed.
if ! python3 - "$REPO_ROOT" "$strict" "$total_checks" <<'PY'
from __future__ import annotations

import glob
import json
import os
import re
import sys
import urllib.parse

repo_root = sys.argv[1]
strict = sys.argv[2] == "true"
total_checks = int(sys.argv[3])

failed = False


def relpath(path: str) -> str:
    return os.path.relpath(path, repo_root)


def report(num: int, label: str, errors: list[str], detail: str = "") -> None:
    global failed
    if errors:
        failed = True
        print(f"FAIL [{num}/{total_checks}] {label} ({len(errors)} issue(s))")
        for err in errors:
            print(f"  - {err}")
    else:
        suffix = f" ({detail})" if detail else ""
        print(f"PASS [{num}/{total_checks}] {label}{suffix}")


def parse_quoted_string(raw: str, quote: str) -> tuple[bool, str]:
    if len(raw) < 2 or not raw.startswith(quote) or not raw.endswith(quote):
        return False, "unclosed quote"
    inner = raw[1:-1]
    if quote == '"':
        try:
            return True, json.loads(raw)
        except json.JSONDecodeError as exc:
            return False, f"invalid double-quoted string: {exc.msg}"
    # Single-quoted YAML string: '' escapes a literal single quote.
    i = 0
    out = []
    while i < len(inner):
        if inner[i] == "'":
            if i + 1 < len(inner) and inner[i + 1] == "'":
                out.append("'")
                i += 2
            else:
                return False, "unescaped single quote inside single-quoted string"
        else:
            out.append(inner[i])
            i += 1
    return True, "".join(out)


def parse_frontmatter(text: str) -> tuple[dict[str, object] | None, list[str]]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None, ["missing opening '---' YAML frontmatter delimiter on line 1"]
    end_idx = None
    for idx in range(1, len(lines)):
        if lines[idx].strip() == "---":
            end_idx = idx
            break
    if end_idx is None:
        return None, ["missing closing '---' YAML frontmatter delimiter"]

    fm_lines = lines[1:end_idx]
    data: dict[str, object] = {}
    errors: list[str] = []
    i = 0
    while i < len(fm_lines):
        raw_line = fm_lines[i]
        lineno = i + 2
        if not raw_line.strip() or raw_line.lstrip().startswith("#"):
            i += 1
            continue
        if raw_line.startswith("\t"):
            errors.append(f"line {lineno}: tab indentation is not allowed in YAML frontmatter")
            i += 1
            continue
        m = re.match(r"^([A-Za-z0-9_-]+):(?:\s*(.*))?$", raw_line)
        if not m:
            errors.append(f"line {lineno}: malformed YAML frontmatter line: {raw_line!r}")
            i += 1
            continue
        key = m.group(1)
        val_raw = (m.group(2) or "").strip()
        if key in data:
            errors.append(f"line {lineno}: duplicate frontmatter key '{key}'")
            i += 1
            continue

        if val_raw in ("|", "|-", "|+", ">", ">-", ">+"):
            block_lines = []
            i += 1
            while i < len(fm_lines) and (fm_lines[i].startswith(" ") or not fm_lines[i].strip()):
                block_lines.append(fm_lines[i].strip())
                i += 1
            data[key] = " ".join(x for x in block_lines if x).strip()
            continue

        if val_raw == "":
            items = []
            i += 1
            while i < len(fm_lines) and (fm_lines[i].startswith(" ") or fm_lines[i].startswith("- ")):
                item_line = fm_lines[i].strip()
                if item_line.startswith("- "):
                    items.append(item_line[2:].strip())
                elif item_line:
                    errors.append(f"line {i + 2}: unexpected indented line under '{key}': {item_line!r}")
                i += 1
            data[key] = items
            continue

        if val_raw[0] in ('"', "'"):
            ok, parsed = parse_quoted_string(val_raw, val_raw[0])
            if not ok:
                errors.append(f"line {lineno}: key '{key}': {parsed}")
            else:
                data[key] = parsed
        elif val_raw.startswith("["):
            try:
                parsed_list = json.loads(val_raw)
                if not isinstance(parsed_list, list):
                    errors.append(f"line {lineno}: key '{key}' is not a valid list")
                else:
                    data[key] = parsed_list
            except json.JSONDecodeError as exc:
                errors.append(f"line {lineno}: key '{key}' has invalid inline list: {exc.msg}")
        elif val_raw in ("true", "false"):
            data[key] = val_raw == "true"
        else:
            if ": " in val_raw:
                errors.append(f"line {lineno}: key '{key}' has unquoted ': ' in plain scalar")
            data[key] = val_raw
        i += 1

    return data, errors


# ---------------------------------------------------------------------------
# Check 3: YAML frontmatter in skills/*/SKILL.md
# ---------------------------------------------------------------------------
fm_errors: list[str] = []
skills_root = os.path.join(repo_root, "skills")
skill_dirs = sorted(
    d for d in glob.glob(os.path.join(skills_root, "*")) if os.path.isdir(d)
)
disk_skills: list[str] = []

for sdir in skill_dirs:
    dirname = os.path.basename(sdir)
    skill_md = os.path.join(sdir, "SKILL.md")
    if not os.path.isfile(skill_md):
        fm_errors.append(f"{relpath(sdir)}: missing SKILL.md")
        continue
    disk_skills.append(dirname)
    text = open(skill_md, encoding="utf-8").read()
    data, parse_errs = parse_frontmatter(text)
    for err in parse_errs:
        fm_errors.append(f"{relpath(skill_md)}: {err}")
    if data is None:
        continue
    name = data.get("name")
    desc = data.get("description")
    if not isinstance(name, str) or not name.strip():
        fm_errors.append(f"{relpath(skill_md)}: missing or empty 'name' field")
    elif name.strip() != dirname:
        fm_errors.append(
            f"{relpath(skill_md)}: frontmatter name '{name}' does not match directory '{dirname}'"
        )
    if not isinstance(desc, str) or not desc.strip():
        fm_errors.append(f"{relpath(skill_md)}: missing or empty 'description' field")
    if "disable-model-invocation" in data and not isinstance(data["disable-model-invocation"], bool):
        fm_errors.append(
            f"{relpath(skill_md)}: 'disable-model-invocation' must be boolean true/false"
        )
    if "paths" in data:
        paths_val = data["paths"]
        if not isinstance(paths_val, list) or not all(isinstance(p, str) and p for p in paths_val):
            fm_errors.append(f"{relpath(skill_md)}: 'paths' must be a list of non-empty strings")

report(3, "skill frontmatter", fm_errors, f"{len(disk_skills)} skills")


# ---------------------------------------------------------------------------
# Helpers for code fences, markdown links, and GFM heading anchors
# ---------------------------------------------------------------------------
FENCE_OPEN_RE = re.compile(r"^\s{0,3}(`{3,}|~{3,})")


def iter_non_fenced_lines(path: str):
    in_fence = False
    fence_char = ""
    fence_len = 0
    with open(path, encoding="utf-8") as fh:
        for lineno, line in enumerate(fh, 1):
            m = FENCE_OPEN_RE.match(line)
            if m:
                seq = m.group(1)
                if not in_fence:
                    in_fence = True
                    fence_char = seq[0]
                    fence_len = len(seq)
                    continue
                if seq[0] == fence_char and len(seq) >= fence_len and line.strip() == seq:
                    in_fence = False
                    continue
            if not in_fence:
                yield lineno, line


def extract_markdown_links(line: str) -> list[str]:
    """Extract markdown link targets outside inline code spans."""
    targets: list[str] = []
    n = len(line)
    i = 0
    while i < n:
        ch = line[i]
        # Skip inline code spans outside links.
        if ch == "`":
            j = i
            while j < n and line[j] == "`":
                j += 1
            ticks = line[i:j]
            close = line.find(ticks, j)
            if close != -1:
                i = close + len(ticks)
                continue
            i = j
            continue

        if ch == "\\" and i + 1 < n:
            i += 2
            continue

        if ch == "[":
            # Parse balanced [...] allowing inline code spans inside label.
            depth = 1
            k = i + 1
            while k < n and depth > 0:
                if line[k] == "\\" and k + 1 < n:
                    k += 2
                    continue
                if line[k] == "`":
                    j = k
                    while j < n and line[j] == "`":
                        j += 1
                    ticks = line[k:j]
                    close = line.find(ticks, j)
                    if close != -1:
                        k = close + len(ticks)
                        continue
                    k = j
                    continue
                if line[k] == "[":
                    depth += 1
                elif line[k] == "]":
                    depth -= 1
                k += 1

            if depth == 0 and k < n and line[k] == "(":
                # Parse destination (...) with simple balanced parens.
                p_start = k + 1
                p = p_start
                p_depth = 1
                while p < n and p_depth > 0:
                    if line[p] == "\\" and p + 1 < n:
                        p += 2
                        continue
                    if line[p] == "(":
                        p_depth += 1
                    elif line[p] == ")":
                        p_depth -= 1
                    p += 1
                if p_depth == 0:
                    raw_target = line[p_start : p - 1].strip()
                    if raw_target:
                        targets.append(raw_target)
                    i = p
                    continue
        i += 1
    return targets


def clean_link_destination(raw_target: str) -> str:
    if raw_target.startswith("<"):
        end = raw_target.find(">")
        if end != -1:
            return raw_target[1:end].strip()
    # Strip optional title: path "title" or path 'title'
    m = re.match(r'^(\S+)\s+["\'].*["\']$', raw_target)
    if m:
        return m.group(1)
    return raw_target


def gfm_slugify(heading: str) -> str:
    # Remove markdown link URLs, images, HTML tags, inline code ticks, and emphasis.
    text = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", heading)
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"<[^>]+>", "", text)
    text = text.replace("`", "")
    text = re.sub(r"[*~]", "", text)
    text = text.strip().lower()
    text = re.sub(r"[^\w\s-]", "", text)
    return text.replace(" ", "-")


anchor_cache: dict[str, set[str]] = {}


def get_anchors(md_path: str) -> set[str]:
    if md_path in anchor_cache:
        return anchor_cache[md_path]
    anchors: set[str] = set()
    counts: dict[str, int] = {}
    for _, line in iter_non_fenced_lines(md_path):
        hm = re.match(r"^\s{0,3}#{1,6}\s+(.+?)\s*#*\s*$", line)
        if hm:
            base = gfm_slugify(hm.group(1))
            if base in counts:
                counts[base] += 1
                slug = f"{base}-{counts[base]}"
            else:
                counts[base] = 0
                slug = base
            anchors.add(slug)
        for am in re.finditer(r'<a\s+[^>]*(?:id|name)=["\']([^"\']+)["\']', line, re.I):
            anchors.add(am.group(1).lower())
    anchor_cache[md_path] = anchors
    return anchors


# ---------------------------------------------------------------------------
# Check 4: Relative markdown links and #anchors
# ---------------------------------------------------------------------------
md_files = [os.path.join(repo_root, "README.md")]
md_files += sorted(glob.glob(os.path.join(repo_root, "docs", "**", "*.md"), recursive=True))
md_files += sorted(glob.glob(os.path.join(repo_root, "skills", "**", "*.md"), recursive=True))

link_errors: list[str] = []
links_checked = 0
repo_root_real = os.path.realpath(repo_root)

for md_file in md_files:
    if not os.path.isfile(md_file):
        link_errors.append(f"expected markdown file missing: {relpath(md_file)}")
        continue
    for lineno, line in iter_non_fenced_lines(md_file):
        for raw_target in extract_markdown_links(line):
            dest = clean_link_destination(raw_target)
            if re.match(r"^(?:https?:|mailto:|tel:|data:|javascript:)", dest, re.I):
                continue
            links_checked += 1
            if "#" in dest:
                path_part, anchor_part = dest.split("#", 1)
            else:
                path_part, anchor_part = dest, ""
            path_part = urllib.parse.unquote(path_part)
            anchor_part = urllib.parse.unquote(anchor_part)

            if path_part == "":
                resolved = md_file
            else:
                resolved = os.path.normpath(os.path.join(os.path.dirname(md_file), path_part))

            if not os.path.exists(resolved):
                link_errors.append(
                    f"{relpath(md_file)}:{lineno}: broken link '{dest}' -> {relpath(resolved)}"
                )
                continue

            resolved_real = os.path.realpath(resolved)
            if not (resolved_real == repo_root_real or resolved_real.startswith(repo_root_real + os.sep)):
                link_errors.append(
                    f"{relpath(md_file)}:{lineno}: link escapes repository root: '{dest}'"
                )
                continue

            if anchor_part:
                anchor_target = resolved
                if os.path.isdir(anchor_target):
                    readme_candidate = os.path.join(anchor_target, "README.md")
                    if os.path.isfile(readme_candidate):
                        anchor_target = readme_candidate
                    else:
                        link_errors.append(
                            f"{relpath(md_file)}:{lineno}: anchor '#{anchor_part}' points to directory without README.md: '{dest}'"
                        )
                        continue
                anchors = get_anchors(anchor_target)
                if anchor_part.lower() not in anchors:
                    link_errors.append(
                        f"{relpath(md_file)}:{lineno}: broken anchor '#{anchor_part}' in {relpath(anchor_target)}"
                    )

report(
    4,
    "markdown links and anchors",
    link_errors,
    f"{links_checked} links across {len(md_files)} files",
)


# ---------------------------------------------------------------------------
# Check 5: Exact bijections for playbooks, principles, and skills
# ---------------------------------------------------------------------------
parity_errors: list[str] = []


def title_to_kebab(title: str) -> str:
    cleaned = re.sub(r"[^a-z0-9\s-]", "", title.lower())
    return re.sub(r"\s+", "-", cleaned.strip()).strip("-")


def extract_section(text: str, heading: str) -> str:
    lines = text.splitlines()
    in_sec = False
    out = []
    for line in lines:
        if re.match(rf"^##\s+{re.escape(heading)}\b", line):
            in_sec = True
            continue
        if in_sec and re.match(r"^##\s+", line):
            break
        if in_sec:
            out.append(line)
    return "\n".join(out)


def compare_sets(label: str, expected: list[str], actual: list[str]) -> None:
    seen: set[str] = set()
    dups: list[str] = []
    for item in actual:
        if item in seen and item not in dups:
            dups.append(item)
        seen.add(item)
    exp_set = set(expected)
    act_set = set(actual)
    missing = sorted(exp_set - act_set)
    extra = sorted(act_set - exp_set)
    if dups:
        parity_errors.append(f"{label}: duplicate entries: {', '.join(dups)}")
    if missing:
        parity_errors.append(f"{label}: missing from index: {', '.join(missing)}")
    if extra:
        parity_errors.append(f"{label}: listed in index but missing on disk: {', '.join(extra)}")


readme_path = os.path.join(repo_root, "README.md")
dev_mode_path = os.path.join(repo_root, "skills", "dev-mode", "SKILL.md")
readme_text = open(readme_path, encoding="utf-8").read()
dev_mode_text = open(dev_mode_path, encoding="utf-8").read()

# Playbooks
disk_playbooks = sorted(
    os.path.splitext(os.path.basename(p))[0]
    for p in glob.glob(os.path.join(repo_root, "skills", "dev-mode", "playbooks", "*.md"))
)
dm_playbooks_sec = extract_section(dev_mode_text, "Playbooks")
dm_playbooks: list[str] = []
for line in dm_playbooks_sec.splitlines():
    bm = re.match(r"^\s*-\s+\*\*([^*]+)\*\*", line)
    if not bm:
        continue
    explicit = re.search(r"playbooks/([a-z0-9-]+)\.md", line)
    dm_playbooks.append(explicit.group(1) if explicit else title_to_kebab(bm.group(1)))

readme_playbooks: list[str] = []
for line in readme_text.splitlines():
    if not line.lstrip().startswith("|"):
        continue
    for pm in re.finditer(r"\(\.?/?skills/dev-mode/playbooks/([^/)]+)\.md\)", line):
        readme_playbooks.append(pm.group(1))

compare_sets("skills/dev-mode/SKILL.md playbooks", disk_playbooks, dm_playbooks)
compare_sets("README.md playbooks table", disk_playbooks, readme_playbooks)

# Principles
disk_principles = sorted(
    os.path.splitext(os.path.basename(p))[0]
    for p in glob.glob(
        os.path.join(repo_root, "skills", "dev-mode", "references", "principles", "*.md")
    )
)
dm_principles_sec = extract_section(dev_mode_text, "Principles")
dm_principles: list[str] = []
for line in dm_principles_sec.splitlines():
    bm = re.match(r"^\s*-\s+\*\*([^*]+)\*\*", line)
    if not bm:
        continue
    explicit = re.search(r"references/principles/([a-z0-9-]+)\.md", line)
    dm_principles.append(explicit.group(1) if explicit else title_to_kebab(bm.group(1)))

readme_principles: list[str] = []
readme_principles_sec = extract_section(readme_text, "Principles")
for line in readme_principles_sec.splitlines():
    if not line.lstrip().startswith("|"):
        continue
    for pm in re.finditer(r"\(\.?/?skills/dev-mode/references/principles/([^/)]+)\.md\)", line):
        readme_principles.append(pm.group(1))

compare_sets("skills/dev-mode/SKILL.md principles", disk_principles, dm_principles)
compare_sets("README.md principles table", disk_principles, readme_principles)

# Skills table parity in README.md
readme_skills: list[str] = []
readme_skills_sec = extract_section(readme_text, "Skills")
for line in readme_skills_sec.splitlines():
    if not line.lstrip().startswith("|"):
        continue
    for sm in re.finditer(r"\[`?/([a-z0-9-]+)`?\]\(\.?/?skills/([^/)]+)/SKILL\.md\)", line):
        label_slug, path_slug = sm.group(1), sm.group(2)
        if label_slug != path_slug:
            parity_errors.append(
                f"README.md skills table: label '/{label_slug}' does not match path 'skills/{path_slug}/SKILL.md'"
            )
        readme_skills.append(path_slug)

compare_sets("README.md skills table", disk_skills, readme_skills)

report(
    5,
    "index parity",
    parity_errors,
    f"{len(disk_playbooks)} playbooks, {len(disk_principles)} principles, {len(disk_skills)} skills",
)


# ---------------------------------------------------------------------------
# Check 6: Zero stale references to deleted upstream items
# ---------------------------------------------------------------------------
stale_tokens = [
    "watch-pr",
    "autopilot-full",
    "autopilot-stack",
    "visual-parity",
    "runtime-forensics",
    "trace-forensics",
    "decision-log-template.tsv",
    "fk-comments",
    "carpet-bomb",
    "grunt-speak",
    "fix-mistakes",
    "write-clean",
    "prune-docs",
    "skills/bro/",
    "../bro/",
    "skills/prove-it/",
    "../prove-it/",
    "skills/send-it/",
    "../send-it/",
    "skills/recon/",
    "../recon/",
    "authoring-a-skill",
    "opening-a-pr",
    "autonomous-run",
    "perf-issue",
    "session-pickup",
    "playbooks/babysit.md",
    "playbooks/shipping.md",
    "playbooks/autopilot.md",
    "playbooks/eval.md",
    "./babysit.md",
    "./shipping.md",
    "./autopilot.md",
    "./eval.md",
]
stale_slash_re = re.compile(r"(?<![A-Za-z0-9_.-])/(?:bro|prove-it|send-it|recon)(?![A-Za-z0-9_-])")
stale_errors: list[str] = []
self_rel = os.path.normpath("scripts/validate-repo.sh")

for dirpath, dirnames, filenames in os.walk(repo_root):
    dirnames[:] = sorted(d for d in dirnames if d != ".git")
    for fn in sorted(filenames):
        full = os.path.join(dirpath, fn)
        rel = os.path.normpath(relpath(full))
        if rel == self_rel:
            continue
        try:
            with open(full, encoding="utf-8") as fh:
                for lineno, line in enumerate(fh, 1):
                    for tok in stale_tokens:
                        if tok in line:
                            stale_errors.append(f"{rel}:{lineno}: stale reference '{tok}'")
                    for sm in stale_slash_re.finditer(line):
                        stale_errors.append(f"{rel}:{lineno}: stale reference '{sm.group(0)}'")
        except UnicodeDecodeError:
            continue

report(6, "stale upstream references", stale_errors)


# ---------------------------------------------------------------------------
# Check 7 (--strict): AWS region fallback, CDK offline/read-only flags, em dashes
# ---------------------------------------------------------------------------
if strict:
    strict_errors: list[str] = []

    # (a) Zero bare 'aws configure get region' without '|| true' fallback
    aws_region_re = re.compile(r"\baws\s+configure\s+get\s+region\b")
    fallback_re = re.compile(r"[^`\n|]*\|\|\s*true\b")
    aws_scan_files = list(md_files)
    install_sh = os.path.join(repo_root, "install.sh")
    if os.path.isfile(install_sh):
        aws_scan_files.append(install_sh)
    aws_scan_files += sorted(glob.glob(os.path.join(repo_root, "scripts", "**", "*.sh"), recursive=True))
    aws_scan_files += sorted(glob.glob(os.path.join(repo_root, "skills", "**", "*.sh"), recursive=True))

    for path in aws_scan_files:
        rel = os.path.normpath(relpath(path))
        if rel == self_rel or not os.path.isfile(path):
            continue
        with open(path, encoding="utf-8") as fh:
            for lineno, line in enumerate(fh, 1):
                for m in aws_region_re.finditer(line):
                    if not fallback_re.match(line[m.end() :]):
                        strict_errors.append(
                            f"{rel}:{lineno}: bare 'aws configure get region' without '|| true' fallback"
                        )

    # (b) Check flags on examples that claim to be offline or read-only.
    ro_offline_re = re.compile(r"\b(?:read-only|offline)\b", re.I)
    offline_re = re.compile(r"\boffline\b", re.I)
    cdk_diff_re = re.compile(r"\bcdk\s+diff\b|`cdk\s+synth`/`diff`")
    method_tpl_re = re.compile(r"--method(?:=|\s+)template\b")
    cdk_synth_re = re.compile(r"\bcdk\s+synth\s+--strict\b[^`,;|&\n]*")

    for path in md_files:
        if not os.path.isfile(path):
            continue
        rel = relpath(path)
        with open(path, encoding="utf-8") as fh:
            for lineno, line in enumerate(fh, 1):
                if ro_offline_re.search(line) and cdk_diff_re.search(line):
                    if not method_tpl_re.search(line):
                        strict_errors.append(
                            f"{rel}:{lineno}: read-only/offline 'cdk diff' without '--method=template'"
                        )
                if offline_re.search(line):
                    for command in cdk_synth_re.finditer(line):
                        if "--no-lookups" not in command.group():
                            strict_errors.append(
                                f"{rel}:{lineno}: offline 'cdk synth --strict' without '--no-lookups'"
                            )

    # (c) Zero em dashes outside fenced code blocks in prose-hygiene targets
    em_dash = "\u2014"
    em_targets = (
        sorted(glob.glob(os.path.join(repo_root, "docs", "guide", "*.md")))
        + [
            os.path.join(repo_root, "skills", "clean-docs", "SKILL.md"),
            os.path.join(repo_root, "skills", "unslop", "SKILL.md"),
            os.path.join(repo_root, "skills", "school-me", "SKILL.md"),
            os.path.join(repo_root, "skills", "dev-mode", "playbooks", "blind-eval.md"),
        ]
        + sorted(glob.glob(os.path.join(repo_root, "skills", "dev-help", "references", "*.md")))
    )
    for path in em_targets:
        if not os.path.isfile(path):
            strict_errors.append(f"{relpath(path)}: expected strict em-dash target missing")
            continue
        rel = relpath(path)
        for lineno, line in iter_non_fenced_lines(path):
            if em_dash in line:
                strict_errors.append(f"{rel}:{lineno}: em dash outside fenced code block")

    report(
        7,
        "strict checks",
        strict_errors,
        "aws region fallback, CDK offline/read-only flags, em dashes",
    )

sys.exit(1 if failed else 0)
PY
then
  failures=$((failures + 1))
fi

if [[ "$failures" -gt 0 ]]; then
  exit 1
fi
