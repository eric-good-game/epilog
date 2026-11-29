---
name: bootstrap-context
description: Builds project-context.md and current-state.md, from the real repository (existing project) or from vision.md and the human (new project). Use once when adopting the system.
---

# Bootstrap context

1. If docs/work/project-context.md or docs/work/current-state.md already
   exists, show it and ask whether to update it; do not overwrite it silently.
2. Decide the case:
   - **Existing project** (the repository has application code): go to step 3.
   - **New project** (only the kit, docs and config): go to step 4.
3. Existing project:
   - Invoke the code-explorer subagent on the whole repository. Ask it to cover:
     frontend, backend, database, infrastructure and environments, package
     manager and scripts, testing and CI, deployment, existing conventions,
     sensitive data and compliance.
   - Fill the Commands section of AGENTS.md with the real scripts found.
   - If docs/product/vision.md does not exist, tell the human to run
     /discovery in the product session after this skill.
   - Go to step 5.
4. New project:
   - Read docs/product/vision.md. If it is not on the current branch, ask the
     human for the Discovery branch and read it with
     `git show <branch>:docs/product/vision.md`. If there is no vision yet,
     stop and ask the human to run /discovery in the product session first.
   - Summarize the product in the "Producto" section of project-context.md
     and link to vision.md for hypotheses, thresholds and scope; do not copy
     them.
   - Ask the human for the stack (language, runtime, package manager, test
     tool), one decision at a time, proposing options that fit the MVP.
     Undecided items go to "Preguntas abiertas".
   - Do not ask about decisions that need an ADR (storage, data format,
     boundaries between slices): list them in "Preguntas abiertas" as
     "pendiente de ADR (/adr o /plan-feature)".
   - current-state.md: "Sin slices implementados", with the date.
   - Fill the TODO(stack) items of AGENTS.md (Commands) and
     docs/engineering/conventions.md only with what the human decided; leave
     the rest as TODO and list it as an open question.
5. Write docs/work/project-context.md and docs/work/current-state.md using
   docs/templates/project-context.md and docs/templates/current-state.md.
   If docs/engineering/testing.md does not exist, create it from
   docs/templates/testing.md with what is known of the stack; leave the rest
   as TODO.
   Only verified or human-confirmed information; anything else goes to
   "Preguntas abiertas".
6. List what the human must still answer.
7. Show the documentation diff and wait for approval. Do not commit; the human
   commits through /commit, on a chore/bootstrap-context branch created from
   the main branch.
