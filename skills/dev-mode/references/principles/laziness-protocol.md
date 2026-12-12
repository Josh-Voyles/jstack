# Laziness Protocol

- **Exhaust what exists first.** Before writing new code, stop at the first option that fits: skip unrequested work, reuse existing code in the codebase, use the standard library or a native platform feature, or use an installed dependency. Do not add a new dependency when a few lines or an existing tool covers the need.
- **Consolidate decisions.** Do not repeat the same choice in several places. Put it behind one source of truth and pass the result as a simple flag.
- **Minimize the diff.** Solve the whole request, including affected callers. Remove obsolete code. Skip speculative options, single-use wrappers, and unrelated cleanup. Keep validation at trust boundaries, error handling, and accessibility intact.
- **Justify each new test.** Name the observable regression it catches that an existing check misses. Prefer extending a relevant test over building another fixture.
