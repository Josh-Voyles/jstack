---
name: sound-smart
description: "Teach expert vocabulary from neighboring fields and rewrite your problem description with it. Use for /sound-smart."
disable-model-invocation: true
---

Teach the operator the expert words for what they are building. Start from their own files, code and description, not a summary. Stay read-only: write no files, run no mutating commands, and stop after delivering the vocabulary and rewritten description without implementing changes.

If their description could name more than one problem, first list the two or three problems it could be, each with the one term that names it and the sign that would tell it apart from the others. Then teach the words for the most likely one and say why you picked it.

1. Give 8 to 12 terms, ranked by how much each would change what gets built. For each, give the word and its meaning in one plain sentence, the part of their description it names, one real project, paper or system that uses it that way, with a link, and what it lets them ask an agent for.
2. Pick 2 or 3 neighboring fields that solved the same shape of problem under other names. For each, say what carries over, where the analogy breaks, and which terms come back.
3. Name what they didn't mention but should care about.
4. Rewrite their description with the new words.

When web access is available, follow Data Hygiene in [Safety Gates](../dev-mode/references/safety-gates.md): never send customer AWS account IDs, ARNs, private IPs, SAP SIDs, hostnames, or CUI into web queries. Open every link and confirm it uses the term that way and cut any citation you can't confirm. When offline or network-restricted, note that links could not be fetched and cite only primary specs, papers, or projects you are certain of. No padding.
