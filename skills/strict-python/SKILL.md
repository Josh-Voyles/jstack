---
name: strict-python
description: "Python conventions for typing, subprocesses, error handling, and focused tests. Use for /strict-python or .py files."
paths: ["**/*.py"]
---

# Strict Python

Apply [**type-system-discipline**](../dev-mode/references/principles/type-system-discipline.md), [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md), and [Safety Gates](../dev-mode/references/safety-gates.md).

## Rules

| Rule | Standard |
|---|---|
| Type every boundary | Annotate function signatures and return types. Model domain shapes with `dataclass(frozen=True)`, `TypedDict`, `Enum`, or `Literal` instead of untyped nested dicts. |
| Explicit `None` and errors | Narrow `Optional` values explicitly. Catch specific exceptions; never use bare `except:` or swallow `Exception` silently. |
| Safe `subprocess` | Pass argument lists to `subprocess.run([...], check=True, capture_output=True, text=True)` with explicit timeouts. Never pass `shell=True` with interpolated variables. |
| `pathlib` and temp files | Use `pathlib.Path` for paths and `tempfile.TemporaryDirectory` / `NamedTemporaryFile` (with `0o600` for sensitive scratch) instead of hardcoded `/tmp/...` paths. |
| Diagnostics | Keep logs separate from command output. Use `logging` with useful context and redact credentials and private data. |
| External clients | Use typed exceptions or stable error codes. Respect pagination, set timeouts, and bound retries to safe operations. |
| Mutating CLIs | Check the target and support a dry run without live calls. Retries must converge on the same result. |
| Boundary tests | Test observable behavior with the project's test runner. Stub only unavailable external boundaries. Run configured lint and type checks when available. |
| Minimal comments | No narrating comments or silent `# type: ignore`, `# noqa`, or `# nosec` suppressions; read [`../kill-comments/SKILL.md`](../kill-comments/SKILL.md) directly for comment hygiene. |
