# Build the Lever

For repetitive sweeps, migrations, multi-item audits, or rerunnable verification checks with no existing repo tool, build the smallest script, codemod, generator, or check that does or proves it instead of doing it by hand.

- Do the first unit by hand, then build the tool and prove it by rerunning it on that unit. Make it safe to rerun.
- A deterministic tool beats fan-out. When you do fan out, write the recipe, the verification contract, and the fences as one skill the delegates read and cannot edit.
- Exhaust existing repo scripts and tests first (`laziness-protocol`); create a new tool only when it replaces error-prone hand work or produces a rerunnable verification artifact. Commit it when the work outlives the session.
- Build the smallest script that does or proves the job, never a framework.
