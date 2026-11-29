---
name: review-plan
description: Product role, Review plan mode. Checks in an isolated context that the plan of a feature covers its spec, without editing it.
argument-hint: feature-name
disable-model-invocation: true
context: fork
agent: plan-reviewer
background: false
---

Session role: !`printenv AI_ROLE || echo none`
If the session role is not `product`, stop and report that this skill runs
only in the product session (`scripts/product-session.sh`).

Review the plan of feature "$ARGUMENTS", on branch feature/$ARGUMENTS.
If no feature was given, list the feature/* branches that have a plan.md in
Borrador; use the only one and say so, or stop and report the candidates
(this context cannot ask the human).

1. Read AGENTS.md, docs/work/project-context.md and docs/work/current-state.md.
2. Read on branch feature/$ARGUMENTS, without checking it out:
   - list files: `git ls-tree -r --name-only feature/$ARGUMENTS -- docs/work/tasks/$ARGUMENTS docs/work/notices docs/product/notices docs/architecture/decisions`
   - read each one: `git show feature/$ARGUMENTS:<path>`
   Files to review: the spec docs/product/features/$ARGUMENTS.md, the plan
   docs/work/tasks/$ARGUMENTS/plan.md, the task specs
   docs/work/tasks/$ARGUMENTS/<nn>-<slug>.md, the ADRs the plan references and
   the notices docs/work/notices/$ARGUMENTS.md and
   docs/product/notices/$ARGUMENTS.md, if they exist.
3. Check and report using the format of your definition:
   - every acceptance criterion is covered by at least one task;
   - every non-functional requirement is covered by a task or by the
     validation strategy;
   - every task spec is self-contained and has Estado, Riesgo and Modo;
   - every risk has an answer.
