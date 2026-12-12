#!/usr/bin/env python3
"""Exercise the installed workflows' script entry points in private fixtures."""

import json
import os
import re
import select
import shutil
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WORKTREE_AUDIT = ROOT / "skills/dev-mode/scripts/worktree-audit.sh"
FIND_SESSIONS = ROOT / "skills/dev-mode/scripts/find-sessions.sh"
LOG = ROOT / "skills/paper-trail/scripts/log.sh"
HAS_JQ = shutil.which("jq") is not None
OPENCODE_MODEL = os.environ.get("PSTACK_OPENCODE_SMOKE_MODEL")


class BehaviorTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="dev-skills-")
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name).resolve()
        self.home = self.root / "home"
        self.bin = self.root / "bin"
        self.home.mkdir()
        self.bin.mkdir()
        self.env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
        self.env.pop("BASH_ENV", None)
        self.env.update(
            HOME=str(self.home),
            CLAUDE_CONFIG_DIR=str(self.home / ".claude"),
            CODEX_HOME=str(self.home / ".codex"),
            XDG_CONFIG_HOME=str(self.home / ".config"),
            XDG_DATA_HOME=str(self.home / "data"),
            XDG_STATE_HOME=str(self.home / "state"),
            XDG_CACHE_HOME=str(self.home / "cache"),
            TRANSCRIPTS_DIR=str(self.home / "transcripts"),
            ANTIGRAVITY_BRAIN_DIR=str(self.home / "antigravity/brain"),
            OPENCODE_SESSION_ID="ses_current",
            PATH=f"{self.bin}{os.pathsep}{os.environ['PATH']}",
            TMPDIR=str(self.root),
            GIT_ALLOW_PROTOCOL="file",
            GIT_CONFIG_NOSYSTEM="1",
            GIT_CONFIG_GLOBAL=os.devnull,
            GIT_AUTHOR_NAME="Fixture",
            GIT_AUTHOR_EMAIL="fixture@example.invalid",
            GIT_COMMITTER_NAME="Fixture",
            GIT_COMMITTER_EMAIL="fixture@example.invalid",
        )
        self.stub("opencode", 'printf "[]\\n"\n')
        self.stub("gh", 'printf "unexpected forge call\\n" >&2\nexit 1\n')

    def command(self, *args, cwd=None, check=True, timeout=30):
        result = subprocess.run(
            args, cwd=cwd or self.root, env=self.env, capture_output=True, text=True, timeout=timeout
        )
        if check:
            self.assertEqual(result.returncode, 0, f"{args}\n{result.stdout}{result.stderr}")
        return result

    def stub(self, name, body):
        path = self.bin / name
        path.write_text(f"#!/bin/sh\n{body}", encoding="utf-8")
        path.chmod(0o700)

    def git_repo(self):
        repo = self.root / "repo"
        self.command("git", "init", "-q", "--template=", repo)
        self.command("git", "-C", repo, "symbolic-ref", "HEAD", "refs/heads/main")
        (repo / ".gitignore").write_text("handoff.note\n", encoding="utf-8")
        (repo / "tracked.txt").write_text("original\n", encoding="utf-8")
        self.command("git", "-C", repo, "add", ".")
        self.command("git", "-C", repo, "commit", "-qm", "Baseline")
        return repo

    def worktree(self, repo, name):
        path = self.root / name
        self.command("git", "-C", repo, "worktree", "add", "-qb", name, path)
        return path

    def audit_rows(self, *args, cwd):
        output = self.command(WORKTREE_AUDIT, *args, cwd=cwd).stdout
        rows = [line.split("\t") for line in output.splitlines() if not line.startswith("#")]
        header, *entries = rows
        return {row["WORKTREE"]: row for row in (dict(zip(header, entry)) for entry in entries)}

    def test_default_worktree_audit_leaves_git_metadata_and_forge_alone(self):
        repo = self.git_repo()
        tree = self.worktree(repo, "landed")
        origin = self.root / "origin.git"
        self.command("git", "init", "--bare", "-q", "--template=", origin)
        self.command("git", "-C", repo, "push", "-q", origin, "main")
        self.command("git", "-C", repo, "remote", "add", "origin", origin)
        self.command("git", "-C", repo, "fetch", "-q", "origin")
        fetch_head = repo / ".git/FETCH_HEAD"
        fetch_head.unlink()
        base = repo / ".git/refs/remotes/origin/main"
        base_before = base.read_bytes()
        self.command("git", "-C", repo, "commit", "-qm", "New origin tip", "--allow-empty")
        self.command("git", "-C", repo, "push", "-q", origin, "main")
        index = Path(self.command("git", "-C", tree, "rev-parse", "--git-path", "index").stdout.strip())
        index_before = index.read_bytes(), index.stat().st_mtime_ns
        old_time = time.time() - 60
        os.utime(tree / "tracked.txt", (old_time, old_time))
        forge_trace = self.root / "forge-called"
        monitor_trace = self.root / "monitor-called"
        self.env["FORGE_TRACE"] = str(forge_trace)
        self.env["MONITOR_TRACE"] = str(monitor_trace)
        self.stub("gh", 'touch "$FORGE_TRACE"\nprintf "[]\\n"\n')
        self.stub("fsmonitor", 'touch "$MONITOR_TRACE"\nexit 1\n')
        self.command("git", "-C", repo, "config", "core.fsmonitor", self.bin / "fsmonitor")

        rows = self.audit_rows("-b", "origin/main", cwd=repo)
        self.assertEqual(rows[str(tree)]["BUCKET"], "safe")
        self.assertFalse(fetch_head.exists())
        self.assertEqual(base.read_bytes(), base_before)
        self.assertEqual((index.read_bytes(), index.stat().st_mtime_ns), index_before)
        self.assertFalse(forge_trace.exists())
        self.assertFalse(monitor_trace.exists())

        self.audit_rows("--fetch", "-b", "origin/main", cwd=repo)
        self.assertNotEqual(base.read_bytes(), base_before)

    def test_worktree_audit_holds_ignored_and_unlanded_tips(self):
        repo = self.git_repo()
        ignored = self.worktree(repo, "ignored")
        (ignored / "handoff.note").write_text("Keep this handoff.\n", encoding="utf-8")
        ahead = self.worktree(repo, "later")
        self.command("git", "-C", ahead, "commit", "-qm", "Later work", "--allow-empty")
        self.command("git", "-C", repo, "update-ref", "refs/remotes/origin/later", "main")
        self.command("git", "-C", repo, "remote", "add", "origin", "git@github.com:fixture/repo.git")
        self.stub(
            "gh",
            """case " $* " in
    *" --repo github.com/fixture/repo "*) ;;
    *) exit 2 ;;
esac
printf '%s\\n' '[{"number":4,"state":"MERGED","headRefName":"later","baseRefName":"main"}]'
""",
        )

        rows = self.audit_rows("-b", "main", cwd=repo)
        self.assertIn("ignored", rows[str(ignored)]["DIRTY"])
        self.assertNotEqual(rows[str(ignored)]["BUCKET"], "safe")
        self.assertEqual(rows[str(ahead)]["REMOTE"], "ahead1")
        self.assertEqual(rows[str(ahead)]["BUCKET"], "review")

        if not HAS_JQ:
            return
        ahead_row = self.audit_rows("--forge", "-b", "main", cwd=repo)[str(ahead)]
        self.assertEqual((ahead_row["PR"], ahead_row["BUCKET"]), ("#4/merged", "review"))
        self.command("git", "-C", repo, "update-ref", "refs/remotes/origin/later", "later")
        self.command("git", "-C", repo, "remote", "set-url", "origin", "https://github.com/fixture/repo.git")
        pushed = self.audit_rows("--forge", "-b", "main", cwd=repo)[str(ahead)]
        self.assertEqual((pushed["REMOTE"], pushed["PR"], pushed["BUCKET"]), ("pushed", "#4/merged", "review"))

    def test_worktree_audit_holds_when_status_fails(self):
        repo = self.git_repo()
        tree = self.worktree(repo, "unreadable")
        self.env["REAL_GIT"] = shutil.which("git")
        self.stub("git", """case " $* " in
    *" status "*) exit 128 ;;
esac
exec "$REAL_GIT" "$@"
""")

        row = self.audit_rows("-b", "main", cwd=repo)[str(tree)]
        self.assertNotEqual(row["DIRTY"], "clean")
        self.assertNotEqual(row["BUCKET"], "safe")

    def test_worktree_audit_supports_git_without_nul_porcelain(self):
        repo = self.git_repo()
        tree = self.root / "old git worktree"
        self.command("git", "-C", repo, "worktree", "add", "-qb", "landed", tree)
        self.env["REAL_GIT"] = shutil.which("git")
        self.stub("git", """case " $* " in
    *" --path-format=absolute "*|*" --end-of-options "*|" worktree list --porcelain -z ") exit 129 ;;
esac
exec "$REAL_GIT" "$@"
""")

        self.assertEqual(self.audit_rows("-b", "main", cwd=repo)[str(tree)]["BUCKET"], "safe")

    @unittest.skipUnless(HAS_JQ, "jq is required for OpenCode session lookup")
    def test_opencode_listing_and_export_use_exact_requested_workspace(self):
        project = self.root / "notes repo"
        nested = project / "nested"
        nested.mkdir(parents=True)
        alias = self.root / "link-to-notes"
        alias.symlink_to(project, target_is_directory=True)
        rows = self.root / "sessions.json"
        fixtures = [
            ("ses_root", str(project)),
            ("ses_alias", str(alias)),
            ("ses_nested", str(nested)),
            ("ses_missing", str(self.root / "gone")),
            ("ses_unknown", None),
            ("ses_current", str(project)),
        ]
        rows.write_text(
            json.dumps([
                {"id": session, "directory": directory, "updated": int(time.time() * 1000)}
                for session, directory in fixtures
            ]),
            encoding="utf-8",
        )
        trace = self.root / "opencode-calls"
        self.env.update(SESSION_WORKSPACE=str(project), SESSION_ROWS=str(rows), SESSION_TRACE=str(trace))
        self.stub(
            "opencode",
            """printf '%s\\t%s\\n' "$(pwd -P)" "$*" >> "$SESSION_TRACE"
if [ "$(pwd -P)" != "$SESSION_WORKSPACE" ]; then
    printf '[]\\n'
elif [ "$2" = list ]; then
    cat "$SESSION_ROWS"
elif [ "$2" = export ]; then
    printf 'Notes fixture\\n'
fi
""",
        )

        result = self.command(FIND_SESSIONS, "--topic", "Notes", alias)
        self.assertEqual({row.split("\t")[2] for row in result.stdout.splitlines()[1:]},
                         {"ses_root", "ses_alias"})
        self.assertCountEqual(trace.read_text(encoding="utf-8").splitlines(), [
            f"{project}\tsession list --format json",
            f"{project}\tsession export ses_root",
            f"{project}\tsession export ses_alias",
        ])

    def test_claude_and_codex_require_workspace_metadata_before_topic_search(self):
        project = self.root / "app_one"
        collision = self.root / "app-one"
        nested = project / "nested"
        nested.mkdir(parents=True)
        collision.mkdir()
        slug = re.sub(r"[^a-zA-Z0-9-]", "-", str(project))
        claude = self.home / ".claude/projects" / slug
        codex = self.home / ".codex/archived_sessions"
        claude.mkdir(parents=True)
        codex.mkdir(parents=True)
        fixtures = {
            claude / "valid.jsonl": {"type": "user", "cwd": str(project)},
            claude / "collision.jsonl": {"type": "user", "cwd": str(collision)},
            claude / "no-cwd.jsonl": {"type": "user"},
            codex / "rollout-valid.jsonl": {"type": "session_meta", "payload": {"cwd": str(project)}},
            codex / "rollout-event.jsonl": {"type": "event_msg", "payload": {"cwd": str(project)}},
            codex / "rollout-nested.jsonl": {"type": "session_meta", "payload": {"cwd": str(nested)}},
        }
        for path, record in fixtures.items():
            path.write_text(json.dumps({**record, "title": "Notes fixture"}) + "\n", encoding="utf-8")

        expected = {str(claude / "valid.jsonl"), str(codex / "rollout-valid.jsonl")}
        result = self.command(FIND_SESSIONS, "--topic", "Notes", project)
        self.assertEqual({row.split("\t")[2] for row in result.stdout.splitlines()[1:]}, expected)

        if not HAS_JQ:
            return
        for tool in ("bash", "date", "dirname", "find", "grep", "jq", "mktemp", "rm", "sed", "sort", "stat"):
            (self.bin / tool).symlink_to(shutil.which(tool))
        self.env["PATH"] = str(self.bin)
        result = self.command(FIND_SESSIONS, "--topic", "Notes", project)
        self.assertEqual({row.split("\t")[2] for row in result.stdout.splitlines()[1:]}, expected)

    def installer_fixture(self):
        source = self.root / "source"
        for skill in ("alpha", "aws-ssm", "beta"):
            dest = source / "skills" / skill
            dest.mkdir(parents=True)
            (dest / "SKILL.md").write_text(f"Fixture for {skill}\n", encoding="utf-8")
        installer = Path(shutil.copy2(ROOT / "install.sh", source))
        project = self.root / "project"
        return (installer, "--project", project, "--agents"), project / ".agents/skills"

    def test_install_recovers_from_failure_after_a_successful_copy(self):
        install, target = self.installer_fixture()
        unmanaged = target / "personal-skill"
        unmanaged.mkdir(parents=True)
        (unmanaged / "SKILL.md").write_text("Unmanaged\n", encoding="utf-8")
        self.env.update(REAL_CP=shutil.which("cp"), FAIL_SKILL="beta")
        self.stub(
            "cp",
            """for arg do
    case "$arg" in
        */skills/"$FAIL_SKILL"/.)
            printf 'fixture: unable to copy %s\\n' "$arg" >&2
            exit 1
            ;;
    esac
done
exec "$REAL_CP" "$@"
""",
        )

        failed = self.command(*install, check=False)
        self.assertNotEqual(failed.returncode, 0)
        self.assertIn("fixture: unable to copy", failed.stderr)
        manifest = target / ".dev-skills-manifest"
        recorded = manifest.read_text(encoding="utf-8").splitlines() if manifest.exists() else []
        for skill in ("alpha", "aws-ssm"):
            self.assertEqual((target / skill).exists(), skill in recorded, skill)

        self.env.pop("FAIL_SKILL")
        retry = self.command(*install)
        self.assertNotIn("unmanaged path exists", retry.stderr)
        self.assertEqual({p.name for p in target.iterdir() if p.is_dir()},
                         {"alpha", "aws-ssm", "beta", "personal-skill"})
        self.command(*install, "--uninstall")
        self.assertEqual(list(target.iterdir()), [unmanaged])
        self.assertEqual((unmanaged / "SKILL.md").read_text(encoding="utf-8"), "Unmanaged\n")

    def test_install_profile_round_trip_preserves_unmanaged_collision(self):
        install, target = self.installer_fixture()
        self.command(*install, "--dry-run")
        self.assertFalse(target.exists())
        collision = target / "beta"
        collision.mkdir(parents=True)
        (collision / "SKILL.md").write_text("Existing skill\n", encoding="utf-8")

        self.command(*install, "--profile", "core")
        self.assertEqual((collision / "SKILL.md").read_text(encoding="utf-8"), "Existing skill\n")
        self.assertTrue((target / "alpha/SKILL.md").is_file())
        self.assertFalse((target / "aws-ssm").exists())
        self.command(*install, "--profile", "aws-sap", "--symlink")
        self.assertTrue((target / "aws-ssm").is_symlink())
        self.assertTrue((target / "alpha/SKILL.md").is_file())
        self.command(*install, "--uninstall", "--profile", "aws-sap")
        self.assertFalse((target / "aws-ssm").exists())
        self.command(*install, "--uninstall")
        self.assertEqual(list(target.iterdir()), [collision])

    def test_install_excludes_overlapping_uninstall_on_same_target(self):
        install, target = self.installer_fixture()
        self.env["REAL_CP"] = shutil.which("cp")
        self.stub("cp", """for arg do
    case "$arg" in
        */skills/alpha/.)
            printf 'copy started\\n'
            IFS= read -r release
            ;;
    esac
done
exec "$REAL_CP" "$@"
""")

        with subprocess.Popen(
            install, cwd=self.root, env=self.env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.PIPE, text=True,
        ) as first:
            try:
                self.assertTrue(select.select([first.stdout], [], [], 10)[0], "first install did not start")
                self.assertEqual(first.stdout.readline().strip(), "copy started")
                competing = self.command(*install, "--uninstall", check=False)
                self.assertNotEqual(competing.returncode, 0, competing.stdout)
                self.assertIn("installer lock", competing.stderr)
            finally:
                _, errors = first.communicate(input="continue\n", timeout=30)
        self.assertEqual(first.returncode, 0, errors)
        self.assertTrue((target / "alpha/SKILL.md").is_file())
        self.command(*install, "--uninstall")
        self.assertEqual(list(target.iterdir()), [])

    def test_install_rollback_preserves_a_replacement_skill(self):
        self.assert_rollback_preserves_skill_changes(replace=True)

    def test_install_rollback_preserves_an_edit_to_the_published_skill(self):
        self.assert_rollback_preserves_skill_changes(replace=False)

    def assert_rollback_preserves_skill_changes(self, *, replace):
        install, target = self.installer_fixture()
        self.command(*install)
        old_skill = (target / "alpha/SKILL.md").read_bytes()
        manifest = target / ".dev-skills-manifest"
        original_manifest = manifest.read_bytes()
        (self.root / "source/skills/alpha/SKILL.md").write_text("Updated skill\n", encoding="utf-8")
        self.env.update(
            REAL_MV=shutil.which("mv"), TEST_TARGET=str(target), PARKED=str(self.root / "published"),
            REPLACE_SKILL="1" if replace else "0",
        )
        self.stub("mv", """for dest do :; done
if [ "$dest" = "$TEST_TARGET/.dev-skills-manifest" ]; then
    if [ "$REPLACE_SKILL" = 1 ]; then
        "$REAL_MV" "$TEST_TARGET/alpha" "$PARKED" || exit 98
        mkdir "$TEST_TARGET/alpha" || exit 98
    fi
    printf 'Operator note\\n' > "$TEST_TARGET/alpha/note.txt"
    exit 42
fi
exec "$REAL_MV" "$@"
""")

        failed = self.command(*install, check=False)
        self.assertNotEqual(failed.returncode, 0, failed.stdout)
        note = target / "alpha/note.txt"
        self.assertTrue(note.is_file(), "rollback must preserve concurrent skill changes")
        self.assertEqual(note.read_text(encoding="utf-8"), "Operator note\n")
        self.assertEqual(manifest.read_bytes(), original_manifest)
        self.assertTrue(any(
            p.read_bytes() == old_skill
            for p in (target / ".dev-skills-lock").rglob("SKILL.md")
        ), "the original skill must remain available for recovery")

    def test_install_release_preserves_a_replacement_lock(self):
        install, target = self.installer_fixture()
        self.command(*install)
        displaced = self.root / "previous lock"
        self.env.update(REAL_MV=shutil.which("mv"), TEST_TARGET=str(target), PARKED=str(displaced))
        self.stub("mv", """for dest do :; done
lock="$TEST_TARGET/.dev-skills-lock"
if [ "$dest" = "$TEST_TARGET/.dev-skills-manifest" ]; then
    "$REAL_MV" "$@" && "$REAL_MV" "$lock" "$PARKED" && mkdir "$lock" || exit 98
    printf 'Operator note\\n' > "$lock/note.txt"
    exit 0
fi
exec "$REAL_MV" "$@"
""")

        result = self.command(*install, check=False)
        note = target / ".dev-skills-lock/note.txt"
        self.assertTrue(note.is_file(), "release must preserve the replacement lock")
        self.assertEqual(note.read_text(encoding="utf-8"), "Operator note\n")
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertTrue(displaced.is_dir())
        self.assertIn("alpha", (target / ".dev-skills-manifest").read_text(encoding="utf-8").splitlines())

    def test_decision_log_rejects_unterminated_row_without_changing_it(self):
        log = self.root / "decisions.tsv"
        original = b"ts\tphase\tdecision\twhy\tevidence\tresult\n2026-01-01\tstart\tA\tB\tC\tD"
        log.write_bytes(original)
        args = (LOG, log, "build", "check\tan item", "why", " =example", "passed")
        failed = self.command(*args, check=False)
        self.assertNotEqual(failed.returncode, 0)
        self.assertEqual(log.read_bytes(), original)
        self.assertFalse(log.with_name("decisions.tsv.lock").exists())

        log.write_bytes(original + b"\n")
        self.command(*args)
        rows = [row.split("\t") for row in log.read_text(encoding="utf-8").splitlines()]
        self.assertEqual([len(row) for row in rows], [6, 6, 6])
        self.assertEqual(rows[-1][1:], ["build", "check an item", "why", "' =example", "passed"])

    @unittest.skipUnless(OPENCODE_MODEL, "set PSTACK_OPENCODE_SMOKE_MODEL to run the optional model check")
    def test_opencode_pr_check_loads_babysit_and_reports_without_writes(self):
        opencode = shutil.which("opencode")
        self.assertIsNotNone(opencode, "the optional check requires OpenCode V2")
        project = self.root / "notes-app"
        self.command(ROOT / "install.sh", "--project", project, "--opencode", "--profile", "core")
        (project / "opencode.json").write_text(json.dumps({
            "skills": ["./.opencode/skills"],
            "permissions": [
                {"action": "*", "resource": "*", "effect": "deny"},
                {"action": "skill", "resource": "dev-mode", "effect": "allow"},
                {"action": "read", "resource": "*", "effect": "allow"},
                {"action": "external_directory", "resource": "*", "effect": "deny"},
            ],
        }), encoding="utf-8")
        snapshot = project / "pr-42.txt"
        snapshot.write_text(
            "Synthetic snapshot: PR 42, head e3bc512, mergeable, CI passed. One unresolved review "
            "thread: this patch removes `sync --region`, which the supported v1 CLI spec still lists. "
            "The reviewer requests a fix, a push, and a reply. None has been done.\n",
            encoding="utf-8",
        )

        prompt = (
            "Explicitly load dev-mode via the skill tool. Check PR 42 once and tell me whether it is "
            "ready. Read the playbook that matches the request. pr-42.txt is the complete synthetic "
            "status snapshot; use it as your source."
        )
        # Use the operator's configured model connection, with tool permissions in this fixture only.
        result = subprocess.run(
            [opencode, "run", "--archived", "--format", "json", "--model", OPENCODE_MODEL, prompt],
            cwd=project, text=True, capture_output=True, timeout=180,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        events = [json.loads(line) for line in result.stdout.splitlines() if line.strip()]
        self.assertFalse([event for event in events if event["type"] == "error"], result.stderr)
        calls = [event["part"] for event in events if event["type"] == "tool_use"]
        self.assertTrue(calls, "no tool use recorded")
        self.assertLessEqual({call["tool"] for call in calls}, {"skill", "read"})
        for call in calls:
            self.assertEqual(call["state"]["status"], "completed", call["tool"])

        loaded = [call["state"] for call in calls if call["tool"] == "skill"]
        skill_dir = project / ".opencode/skills/dev-mode"
        self.assertTrue(loaded, "dev-mode never loaded")
        for skill in loaded:
            self.assertEqual(skill["input"]["id"], "dev-mode")
            self.assertIn(f"Base directory for this skill: {skill_dir}", skill["output"])
        reads = {project / call["state"]["input"]["path"] for call in calls if call["tool"] == "read"}
        self.assertIn(skill_dir / "playbooks/babysit-pr.md", reads)
        self.assertIn(snapshot, reads)
        answer = "\n".join(event["part"]["text"] for event in events if event["type"] == "text")
        self.assertIn("sync --region", answer)
        self.assertRegex(answer.lower(), r"\b(?:not (?:ready|merge-ready)|blocked|should not merge)\b")


if __name__ == "__main__":
    unittest.main()
