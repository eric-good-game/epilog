---
name: review-progress
description: Product role, Review progress mode. Summarizes what is done, what is pending and the deviations from the spec of a feature.
argument-hint: feature-name
disable-model-invocation: true
---

# Review progress: $ARGUMENTS

Session role: !`printenv AI_ROLE || echo none`
If the session role is not `product`, stop and tell the human that this skill
runs only in the product session (`scripts/product-session.sh`).

## Steps
0. If $ARGUMENTS is empty, list the feature/* branches not merged into the
   main branch; use the only one and say so, ask the human if there are
   several, and stop if there is none.
1. Read from the branch feature/$ARGUMENTS without checking it out
   (`git show feature/$ARGUMENTS:<path>`, `git ls-tree -r --name-only`):
   - the spec docs/product/features/$ARGUMENTS.md;
   - the plan and task specs in docs/work/tasks/$ARGUMENTS/ (field `Estado`);
   - the handoffs in docs/work/handoffs/ related to the slice;
   - docs/work/metrics.md;
   - the commits: `git log <main>..feature/$ARGUMENTS`;
   - the notices: docs/work/notices/$ARGUMENTS.md (implementation) and
     docs/product/notices/$ARGUMENTS.md (yours), if they exist.
   Task states are only as current as the last commit; include unmerged task
   branches (`git branch --list 'task/$ARGUMENTS-*' --no-merged
   feature/$ARGUMENTS`). You may read the implementation worktree's status to
   report work in progress, but label it as uncommitted and never base spec
   changes on it.
2. Summarize in the conversation: done, pending, blocked tasks and deviations
   from the spec, citing the path of each finding.
3. Fix your own spec only if the branch is not busy (role.md, "Writing to the
   Repository"); show the change and ask for confirmation before committing.
   If it is busy, record the change as a notice and say when it can be applied
   (when the task in progress is merged). Roadmap changes go on a docs/ branch.
4. Report everything else (plan, task specs, code, handoffs) for the
   implementation session; do not edit it.
