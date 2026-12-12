# Sequence work into verifiable units

Order work as small units that each end in a state you can check, and do not advance until the current one is green.

In a sweep, migration, or run of similar edits, each unit is a bracket: known-good state, one change, run the check, proceed. Run the per-unit check even when a tool does the edits.

Sequence execution in the order that proves the work: write and run the failing test before editing production code (capturing red-then-green output), then commit the test and fix together in one green commit so every commit stays green and bisectable. Land the subtraction before the reshape, and capture the baseline before the treatment.
