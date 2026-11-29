---
name: plan-feature
description: Turns an approved feature spec into plan.md and self-contained task specs. Use in the Architecture phase. Does not modify code.
argument-hint: feature-name
---

# Plan feature: $ARGUMENTS

1. If $ARGUMENTS is empty, list the feature/* branches whose spec is Aprobada
   and has no plan; use the only one and say so, or ask the human.
2. git pull if the branch tracks a remote. If docs/work/project-context.md or
   docs/work/current-state.md does not exist, stop and ask the human to run
   /bootstrap-context first. Read AGENTS.md, project-context.md, current-state.md,
   roadmap.md, docs/product/features/<feature>.md and relevant architecture.
   If the feature spec has open questions, stop and report them.
   Read the open Product notices (`git show
   feature/<feature>:docs/product/notices/<feature>.md`, if it exists).
   Update the open questions of project-context.md that accepted ADRs or
   Product notices have resolved.
3. Invoke code-explorer on the affected area and software-architect for the
   design.
4. Write docs/work/tasks/<feature>/plan.md with docs/templates/plan.md:
   understanding, affected components, approach, decisions, risks, validation
   strategy, out of scope and ordered tasks.
5. Break the plan into task specs docs/work/tasks/<feature>/<nn>-<slug>.md
   with docs/templates/task.md. Each spec must be executable by the
   implementer with no other context: objective, scope, affected areas,
   acceptance criteria, expected tests, risk and mode (Delegado / Directo).
   Fill "Depende de" with the functions and APIs it uses from earlier tasks,
   and check that each one is in the scope of the task that provides it.
   Criteria that need installing dependencies or changing the environment are
   checks of the main session, not acceptance criteria for qa-engineer.
6. If a decision is needed, draft an ADR (Estado: Propuesto) in
   docs/architecture/decisions/ for the product session to complete with /adr.
   If the plan adds user-visible behavior that the spec does not state (a
   rule, a message, a limit), add it to docs/work/notices/<feature>.md,
   separating what the human decided from what you propose.
7. Summarize for the human, including every warning from the subagents
   (missing documents, risks, unknowns) and how the plan answers it.
8. Commit the plan and the task specs in Estado: Borrador (/commit) and ask
   the human to run /review-plan <feature> in the product session. Do not
   modify code.
9. Apply the review fixes the human accepts and commit them.
10. When the human approves, set the plan to Aprobado. Approving the plan
    approves its task specs (set them to Aprobada) unless the human excludes
    one. Commit with /commit, which releases the branch.

To change an approved plan: with human approval, set it and the affected task
specs back to Borrador, then repeat steps 7 to 10.
