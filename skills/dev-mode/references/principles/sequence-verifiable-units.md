# Sequence work into verifiable units

Order work as small units that each end in a state you can check. When verification is blocked, keep dependent work pending and continue independent checks.

In a sweep, migration, or run of similar edits, each unit is a bracket: known-good state, one change, run the check, proceed. Run the per-unit check even when a tool does the edits.

When a focused regression test is practical, capture its failure before the fix and its success afterward. Commit the two together so the commit stays bisectable. Land the subtraction before the reshape, and capture the baseline before the treatment.
