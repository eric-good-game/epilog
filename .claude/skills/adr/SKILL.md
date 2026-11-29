---
name: adr
description: Product role, ADR mode. Writes or completes an ADR in Propuesto state with at least two options and their pros and cons.
argument-hint: decision to document
disable-model-invocation: true
---

# ADR: $ARGUMENTS

Session role: !`printenv AI_ROLE || echo none`
If the session role is not `product`, stop and tell the human that this skill
runs only in the product session (`scripts/product-session.sh`).

## Steps
0. If $ARGUMENTS is empty, ask the human which decision to document.
1. Read docs/architecture/system-overview.md, the ADRs in
   docs/architecture/decisions/ and the slice plan
   (docs/work/tasks/<feature>/plan.md on its branch), if there is one.
   If the implementation session already drafted this ADR, complete that
   draft instead of creating a new one.
2. If you need constraints of the existing code, delegate the exploration to
   the code-explorer subagent and use only what it reports; do not read or
   change code yourself.
3. Present at least two options with pros and cons, and ask the human which
   one they prefer. Record it as the recommended option; do not decide for them.
4. Write docs/architecture/decisions/ADR-XXXX-<slug>.md with
   docs/templates/adr.md, using the next free number, in `Estado: Propuesto`,
   on the slice branch or on a docs/adr-<slug> branch.
5. Show the content, ask for confirmation, commit and release the branch.
   Only the human sets the ADR to Aceptado.

## Done when
- There are at least two options, each with pros and cons.
- Context, requirements, consequences and validation are written.
- The ADR is committed in Propuesto state.
