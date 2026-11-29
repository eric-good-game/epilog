---
name: spec
description: Product role, Spec mode. Writes a feature spec with testable acceptance criteria as the first commit of feature/<feature>.
argument-hint: feature-name
disable-model-invocation: true
---

# Spec: $ARGUMENTS

Session role: !`printenv AI_ROLE || echo none`
If the session role is not `product`, stop and tell the human that this skill
runs only in the product session (`scripts/product-session.sh`).

## Steps
0. If $ARGUMENTS is empty, propose the next slice from "Siguiente" in
   roadmap.md and ask the human to confirm it.
1. Read docs/product/vision.md, docs/product/roadmap.md,
   docs/product/glossary.md and docs/architecture/system-overview.md. If the
   slice branch exists, also read the notices of both roles on it
   (docs/work/notices/$ARGUMENTS.md, docs/product/notices/$ARGUMENTS.md).
   Answer the "Preguntas para su spec" of this slice in roadmap.md.
2. Challenge the scope; if the slice is too large, propose splitting it and
   agree on the split before writing.
3. Check whether the branch feature/$ARGUMENTS exists
   (`git show-ref --verify refs/heads/feature/$ARGUMENTS`).
   - It does not exist: create it from the main branch.
   - It exists: read the spec on it with `git show`, report what is there and
     ask the human how to proceed.
   - If the branch is busy (role.md, "Writing to the Repository"), do not
     commit: record the change as a notice and tell the human.
4. Write docs/product/features/$ARGUMENTS.md with docs/templates/feature.md.
   - Acceptance criteria in Given / When / Then form, each one testable.
   - Unresolved items go to "Preguntas abiertas" and the spec stays
     `Estado: Borrador`. A question that does not block this slice and belongs
     to a future slice goes to that slice's entry in roadmap.md ("Preguntas
     para su spec"), on a docs/roadmap-<feature> branch; never to a document
     that does not exist yet. Set `Estado: Aprobada` only when there are no open
     questions and the human approves.
5. Add the new terms to docs/product/glossary.md in the same commit. Do not
   edit roadmap.md on the slice branch; if the slice moves in the roadmap,
   do it on a docs/roadmap-<feature> branch created from the main branch.
6. Show the content, ask for confirmation, commit
   (`docs(<feature>): add spec`) and release the branch.

## Done when
- Every acceptance criterion is testable.
- Non-functional requirements are written.
- There are no open questions and the spec is Aprobada. Otherwise it is
  committed as Borrador, and you list for the human what is still missing.
