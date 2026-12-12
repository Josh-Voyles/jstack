# Prove It Works

Verify every output by checking the real thing directly: run the feature, read the actual value, inspect the diff. Proxies (file mtimes, self-reports, cached output, "it compiles") do not count. When a check fails, suspect the observation method before the system.

For AWS, CDK, Ansible, SSM, and SAP work, follow [Safety Gates](../safety-gates.md). Start offline with no-lookup CDK synth, saved-template diffs, or local Ansible and other test fixtures. Report what remains unverified; use live reads only within the authorized scope. Live execution requires named approval, including SSM Run Command and Ansible `--check` against real inventory with or without `--diff`.

Script the check when you can. A deterministic script that reruns the comparison beats a one-time look. Keep its output where the human can see it, and commit it only when the trail must be auditable later.
