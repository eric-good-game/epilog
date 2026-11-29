---
name: discovery
description: Product role, Discovery mode. Turns an idea into vision.md and an initial roadmap.md, challenging assumptions and defining hypotheses with metrics.
argument-hint: idea to explore
disable-model-invocation: true
---

# Discovery: $ARGUMENTS

Session role: !`printenv AI_ROLE || echo none`
If the session role is not `product`, stop and tell the human that this skill
runs only in the product session (`scripts/product-session.sh`).

## Steps
0. If $ARGUMENTS is empty, ask the human for the idea to explore.
1. Read docs/product/vision.md and docs/product/roadmap.md if they exist; check
   first (`ls`), do not read missing files.
2. Challenge assumptions, surface contradictions and propose alternatives
   before writing anything.
3. Separate the MVP from future features.
4. Define hypotheses, each with a metric, a threshold and how it is measured.
   Prefer metrics the system already records; if one needs instrumentation,
   mark it as a spec requirement.
5. Write docs/product/vision.md and an initial docs/product/roadmap.md with
   docs/templates/vision.md and docs/templates/roadmap.md, on a
   docs/discovery-<topic> branch created from the main branch.
6. Show the content, ask for confirmation, commit and release the branch.

## Done when
- The problem fits in one sentence.
- There is one primary user.
- The MVP has scope in / out.
- Every hypothesis has a measurable metric and a threshold.

When Discovery is done, if docs/work/project-context.md does not exist, tell
the human to run /bootstrap-context in the implementation session next, and
give them the name of the Discovery branch so it can read vision.md.
