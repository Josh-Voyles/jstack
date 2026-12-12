#!/usr/bin/env bash
# Check the files jstack installs and the indexes people use to find them.
set -euo pipefail

case "${1:-}" in
  ""|--strict) ;; # Older checkouts documented --strict. All checks now run by default.
  -h|--help) echo "Usage: ./scripts/validate-repo.sh"; exit 0 ;;
  *) echo "error: unknown option: $1" >&2; exit 2 ;;
esac
if [[ $# -gt 1 ]]; then
  echo "error: too many arguments" >&2
  exit 2
fi

cd "$(dirname -- "${BASH_SOURCE[0]}")/.."
scripts=(install.sh)
while IFS= read -r -d '' script; do
  scripts+=("$script")
done < <(find scripts skills addons -type f -name '*.sh' -print0)
for script in "${scripts[@]}"; do
  [[ -x "$script" ]] || { echo "$script: not executable" >&2; exit 1; }
  bash -n "$script"
done
if command -v shellcheck >/dev/null; then
  shellcheck -x "${scripts[@]}"
else
  echo "ShellCheck skipped (not installed)"
fi

python3 - <<'PY'
from collections import Counter
import json
from pathlib import Path
import re
import sys
from urllib.parse import unquote, urlsplit

root = Path.cwd()
core = Path("skills")
router = core / "dev-mode"
errors = []


def check_skill(path):
    # jstack uses one-line fields and JSON arrays, a small subset of YAML.
    if not path.is_file():
        raise ValueError("missing SKILL.md")
    match = re.match(r"---\n(.*?)\n---\n", path.read_text(encoding="utf-8"), re.S)
    if not match:
        raise ValueError("missing frontmatter delimiters")
    fields = {}
    for line in match[1].splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        key, sep, value = line.partition(": ")
        if not sep or not re.fullmatch(r"[\w-]+", key) or key in fields:
            raise ValueError(f"invalid or duplicate field: {line}")
        value = value.strip()
        if value.startswith(('"', '[', '{')) or value in ("true", "false", "null"):
            value = json.loads(value)
        elif ": " in value:
            raise ValueError(f"quote {key} containing ': '")
        fields[key] = value
    if fields.get("name") != path.parent.name:
        raise ValueError("name must match the skill directory")
    desc = fields.get("description")
    if not isinstance(desc, str) or not desc.strip():
        raise ValueError("missing description")
    if not isinstance(fields.get("disable-model-invocation", False), bool):
        raise ValueError("disable-model-invocation must be true or false")
    paths = fields.get("paths", [])
    if not isinstance(paths, list) or not all(isinstance(p, str) and p for p in paths):
        raise ValueError("paths must be a list of non-empty strings")


profiles = [core] + [p for p in Path("addons").iterdir() if p.is_dir()]
owners = {}
for profile in profiles:
    for skill in sorted(p for p in profile.iterdir() if p.is_dir()):
        if skill.name in owners:
            errors.append(f"{skill}: conflicts with {owners[skill.name]}/{skill.name}")
        owners[skill.name] = profile
        try:
            check_skill(skill / "SKILL.md")
        except ValueError as exc:
            errors.append(f"{skill}: {exc}")


def prose(path):
    fence = None
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.lstrip().startswith(("```", "~~~")):
            marker = line.lstrip()[:3]
            if fence is None or fence == marker:
                fence = marker if fence is None else None
        elif not fence:
            yield line


files = [Path("README.md")]
for directory in (core, Path("docs"), Path("addons")):
    files.extend(directory.rglob("*.md"))
links = {}
anchors = {}
for path in files:
    lines = list(prose(path))
    anchors[path] = {re.sub(r"[^\w -]", "", line.lstrip("# ").lower()).replace(" ", "-")
                     for line in lines if re.match(r"^#{1,6} ", line)}
    text = re.sub(r"`[^`\n]*`", "", "\n".join(lines))
    links[path] = re.findall(r"\]\(([^)\s]+)\)", text)

for path, targets in links.items():
    profile = next((p for p in profiles if p in path.parents), None)
    for target in targets:
        url = urlsplit(target)
        if url.scheme or url.netloc:
            continue
        dest = path.parent / unquote(url.path) if url.path else path
        try:
            dest = dest.resolve().relative_to(root)
        except ValueError:
            errors.append(f"{path}: link escapes repo: {target}")
            continue
        if profile and profile not in dest.parents and dest != profile:
            errors.append(f"{path}: link outside installed profile: {target}")
        if dest.is_dir() and url.fragment:
            dest /= "README.md"
        if not dest.exists() or (url.fragment and unquote(url.fragment) not in anchors.get(dest, set())):
            errors.append(f"{path}: broken link: {target}")


def check_index(label, expected, entries):
    counts = Counter(entries)
    for name in sorted(set(expected) | counts.keys()):
        if counts[name] != int(name in expected):
            errors.append(f"{label}: {name} listed {counts[name]} times, expected {int(name in expected)}")


readme = Path("README.md").read_text(encoding="utf-8")
tables = "\n".join(line for line in readme.splitlines() if line.startswith("|"))
skills = {name for name, profile in owners.items() if profile == core}
check_index("README skills", skills, re.findall(r"\[`?/([\w-]+)`?\]\(\./skills/\1/SKILL\.md\)", tables))
addons = {f"{profile.name}/{name}/SKILL.md" for name, profile in owners.items() if profile != core}
check_index("add-on catalog", addons, [link for link in links[Path("addons/README.md")] if link.endswith("/SKILL.md")])
mode = (router / "SKILL.md").read_text(encoding="utf-8")
for section, directory in [("Playbooks", "playbooks"), ("Principles", "references/principles")]:
    expected = {p.stem for p in (router / directory).glob("*.md")}
    body = mode.partition(f"\n## {section}\n")[2].split("\n## ", 1)[0]
    entries = []
    for title, tail in re.findall(r"^- \*\*([^*]+)\*\*(.*)$", body, re.M):
        override = re.search(rf"{directory}/([\w-]+)\.md", tail)
        entries.append(override[1] if override else re.sub(r"[^a-z0-9 -]", "", title.lower()).replace(" ", "-"))
    check_index(f"dev-mode {section}", expected, entries)
    check_index(f"README {section}", expected, re.findall(rf"\(\./skills/dev-mode/{directory}/([\w-]+)\.md\)", tables))
    if section == "Principles":
        guide = links[Path("docs/guide/08-principles.md")]
        check_index("principles guide", expected, [Path(link).stem for link in guide if f"/{directory}/" in link])

if errors:
    sys.exit("\n".join(errors))
print(f"Validated {len(skills)} core skills, {len(addons)} add-on skills, links, indexes, and scripts.")
PY
