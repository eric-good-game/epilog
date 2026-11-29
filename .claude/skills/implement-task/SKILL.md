---
name: implement-task
description: Implements one approved task in delegated or direct mode, reviews it and prepares the commit. Use for each task of an approved plan.
argument-hint: task (<nn>-<slug>)
---

# Implement task: $ARGUMENTS

1. If $ARGUMENTS is empty, list the Aprobada task specs of the slice in
   progress; use the only one and say so, or ask the human if there are
   several.
2. Read before starting:
   - `git pull` if the branch tracks a remote.
   - The task spec. Verify it is Aprobada, has no open questions and has
     testable criteria. If not, go back to planning.
   - The latest session handoff (Tipo: Sesión) in docs/work/handoffs/.
   - The open Product notices of the slice (`git show
     feature/<feature>:docs/product/notices/<feature>.md`) and the Product
     commits since your last commit on the slice
     (`git log <your last commit>..feature/<feature> -- docs/product docs/architecture/decisions`).
     If they change this task, stop and report.
3. Check before writing code, on the slice branch:
   - Run the test suite. If it fails, stop and report; do not start on a red
     base.
   - The repository has not changed in a way incompatible with the plan.
   - The functions and APIs of earlier tasks that this task uses (section
     "Depende de" of the task spec) exist. If one is missing, stop and report.
   - For Riesgo Medio or Alto, offer the human a pre-implementation review:
     look for gaps in the task (missing contracts, unhandled cases, conflicts
     with the spec) and report them before writing code.
4. Start the task:
   - Create `task/<feature>-<nn>-<slug>` from feature/<feature>.
   - Set the task spec to "En progreso" and commit it as the first commit of
     the task branch (`chore(<feature>): start <ID> [<ID>]`). Until then the
     slice does not count as busy for the product session.
   - Modo Directo with Riesgo: Alto and a session model that is not
     claude-opus-5-5: tell the human before starting.
5. Implement according to the spec's Modo:
   - Delegado: create a worktree for the task branch
     (`git worktree add ../<repo>-<feature>-<nn> task/<feature>-<nn>-<slug>`),
     install dependencies there after human approval, and invoke the
     implementer subagent with the worktree path and the task spec path.
     Use its defined model for normal risk, and pass claude-opus-5-5 for
     Riesgo: Alto.
   - Directo: implement in the main session on the task branch, following the
     implementer rules, and write the handoff yourself (Tipo: Tarea).
6. Read the handoff.
   - Bloqueado: set the spec to "Bloqueada", present the questions to the
     human and stop. Do not retry without answers.
   - Scope changed: ask for approval before continuing.
   - User-visible behavior that the spec does not state: add it to
     docs/work/notices/<feature>.md.
   - Deviations that change what later tasks of the slice use (signatures,
     contracts, rules): propose the updates to those task specs, to commit
     with this task after human approval.
7. Run /review-code. If the fixes that follow add substantial new logic, run
   /review-code again on those files before presenting the diff.
8. Present the diff, the handoff and the review results to the human for
   approval of the diff. Show new files with
   `git diff --no-index /dev/null <file>` or by reading them; never change the
   index just to show a diff.
9. After approval:
   - Set the spec to "Terminada".
   - Add the task row to docs/work/metrics.md, asking the human for the
     review minutes (docs/templates/metrics.md defines each column).
   - Update "En progreso" in docs/work/current-state.md.
   - Run /commit (separate approval): it merges the task branch into the slice
     branch, proposes deleting it and releases the branch. In Delegado mode,
     remove the task worktree afterwards (`git worktree remove`).
10. After this, nothing pending lives only in the conversation: the human can
    /clear and start the next task. /close-session is for the end of a
    working session.
