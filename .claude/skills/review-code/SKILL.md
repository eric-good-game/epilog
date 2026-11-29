---
name: review-code
description: Independent QA and code review of a task or slice with clean context. Use after implementation.
---

# Review code

1. Invoke qa-engineer with the task spec, the feature spec and the handoff,
   to verify acceptance criteria by running tests.
2. Invoke code-reviewer on the diff of the task branch against the slice branch.
3. Consolidate results: criteria verified / not verified (and "no verificable
   por QA", which the main session must check) and findings by severity. For
   each finding, say whether the recommended fix is proportionate to the
   task's Riesgo or can be accepted as a documented limit. Do not modify files.
4. Record the number of Critical/High findings for metrics.md.
