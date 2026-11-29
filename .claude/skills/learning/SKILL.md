---
name: learning
description: Product role, Learning mode. Records the result of each hypothesis of a release in vision.md and proposes roadmap priorities.
argument-hint: release
disable-model-invocation: true
---

# Learning: $ARGUMENTS

Session role: !`printenv AI_ROLE || echo none`
If the session role is not `product`, stop and tell the human that this skill
runs only in the product session (`scripts/product-session.sh`).

## Steps
0. If $ARGUMENTS is empty, take the latest release in CHANGELOG.md and ask the
   human to confirm it.
1. Read docs/product/vision.md, docs/work/metrics.md, CHANGELOG.md and
   docs/work/current-state.md.
2. On a docs/learning-$ARGUMENTS branch created from the main branch, record
   in vision.md the result of each hypothesis of release $ARGUMENTS
   (Confirmada / Descartada / Pendiente).
   If a metric value is missing, add it to "Preguntas abiertas"; never estimate it.
3. Move the slices closed in this release to "Completado" in roadmap.md, as
   reported in current-state.md and CHANGELOG.md, if the slice close did not
   do it already, and set their specs to Implementada.
4. Propose new priorities for roadmap.md and improvements to the system
   (process, skills, metrics) in the conversation. Edit roadmap.md only after
   the human approves them.
5. Show the content, ask for confirmation, commit and release the branch.

## Done when
- Every hypothesis of the release has a result or an open question.
- The roadmap reflects the closed slices and the approved priorities.
