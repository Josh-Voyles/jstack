---
name: strict-python
description: "Production Python and boto3 standards: typing, ClientError, paginators, waiters, GovCloud safety. Use for /strict-python or .py files."
paths: ["**/*.py"]
---

# Strict Python (automation and boto3)

Apply [**type-system-discipline**](../dev-mode/references/principles/type-system-discipline.md), [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md), and [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md). Pair with official global `aws-sdk-python-usage` for boto3 mechanics; `strict-python` and `safety-gates.md` override partition, FIPS, `/tmp` wire-log hygiene (never log wire debug to `/tmp/botocore.log` or hardcode `us-west-2`), and Always-Pause gates. When SAP workloads are in scope, read [`../sap-govcloud/SKILL.md`](../sap-govcloud/SKILL.md) if installed.

## Rules

| Rule | Standard |
|---|---|
| Type every boundary | Annotate function signatures and return types. Model domain shapes with `dataclass(frozen=True)`, `TypedDict`, `Enum`, or `Literal` instead of untyped nested dicts. |
| Explicit `None` and errors | Narrow `Optional` values explicitly. Catch specific exceptions; never use bare `except:` or swallow `Exception` silently. |
| Safe `subprocess` | Pass argument lists to `subprocess.run([...], check=True, capture_output=True, text=True)` with explicit timeouts. Never pass `shell=True` with interpolated variables. |
| `pathlib` and temp files | Use `pathlib.Path` for paths and `tempfile.TemporaryDirectory` / `NamedTemporaryFile` (with `0o600` for sensitive scratch) instead of hardcoded `/tmp/...` paths. |
| Structured logging | Use `logging` with structured key context (request ID, instance ID, stack name). Never use `print()` for diagnostics or log secrets, credentials, tokens, wire debug dumps to `/tmp/botocore.log`, or CUI. |
| `boto3` `ClientError` handling | Catch modeled `client.exceptions.*` first, then catch `botocore.exceptions.ClientError` branching on `err.response["Error"]["Code"]` for unmodeled codes (`AccessDenied`, `ThrottlingException`). Never string-match human error messages when an AWS error code exists. |
| Paginators and waiters | Always use `client.get_paginator(...)` for list/describe APIs (never assume one page) and `client.get_waiter(...)` instead of hand-rolled `time.sleep` polling loops. |
| Client `Config` and timeouts | Pass `botocore.config.Config(retries={"mode": "standard", "total_max_attempts": 5}, connect_timeout=..., read_timeout=...)` on automation clients (botocore defaults to 60s timeouts; tune explicitly for long or latency-sensitive calls). |
| Partition and GovCloud safety | Never hardcode `arn:aws:` or commercial regions (`us-east-1`, `us-west-2`). Resolve partitions offline via `session.get_partition_for_region(region)` or from STS caller identity (`arn.split(":")[1]`), pass explicit `region_name`, and respect FIPS endpoint settings (`AWS_USE_FIPS_ENDPOINT=true`). |
| Mutating CLI safety | Any script that mutates AWS or host state must support `--dry-run`, pass an explicit GovCloud `region_name` to `boto3.client("sts", region_name=...)` (omitting it hits commercial `sts.amazonaws.com` or raises `NoRegionError`), confirm account ID, partition, and `session.region_name` up front, pause for explicit approval before live mutations, and converge cleanly on retry. |
| Boundary tests | Test business logic with `pytest` using `botocore.stub.Stubber` or `moto` at the AWS boundary. Run `ruff` / `mypy` (or the repo's configured linter/typechecker) cleanly. |
| Minimal comments | No narrating comments or silent `# type: ignore`, `# noqa`, or `# nosec` suppressions; read [`../kill-comments/SKILL.md`](../kill-comments/SKILL.md) directly for comment hygiene. |
