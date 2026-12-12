# Experience First

Start with the task someone is trying to finish. Choose the design that makes that task simpler and mistakes easier to recover from, even if another implementation is more convenient.

Walk the main path and one failure path as the person using the result. In a UI, can they see what happened and recover without losing their work? For a CLI, can they tell how to fix a bad input? For a library, can the caller use the common case without learning the internals? For infrastructure, can the operator see what might be replaced before it happens?

Cut options that serve no real workflow. If the choice is unclear, [prototype the interaction](../../playbooks/prototype.md). When two designs work equally well for users, prefer the one the next maintainer can understand fastest.
