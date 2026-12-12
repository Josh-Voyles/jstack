### Forensics

Diagnose a symptom from a captured artifact or authorized observation. Keep the investigation read-only under [Safety Gates](../references/safety-gates.md).

1. **Start with the signal.** For existing logs, profiles, traces, crash dumps, or support bundles, record the time range, source, and version. Preserve the original. Parse locally with the matching profiler or tools such as `jq`, `rg`, and `sqlite3`. Use private scratch space only when permitted. Normalize timestamps and redact sensitive fields before sharing.
2. **Collect only missing evidence.** For an authorized local process, use the relevant runtime profiler, `perf`, `sample`, or browser tools. For remote services, use permitted logs and metrics. Never restart, instrument, or execute commands on a remote host as part of diagnosis.
3. **Narrow the cause.** Isolate the hot call path, blocked thread, retained object, failing request, or configuration change. Correlate events by timestamp and request ID. Compare a healthy trace or replay the failure in a disposable local process when feasible.
4. **Map back to the source.** Cite the symbol, line, configuration, or task. Distinguish a confirmed mechanism from an artifact-backed hypothesis. If symbols, access, or a comparison are missing, name the gap and the next useful observation.

**Reply:** signal, finding, evidence, location, and confidence. Hand off to Bug fix, Infra change, or Perf fix only if the user requested a fix.
