---
name: close-session
description: Closes a working session - session handoff, pending metrics, state updates and commit. Use at the end of a working session, not between tasks.
---

# Close session

1. Before writing, list the Product commits since your last commit on the
   slice (`git log <your last commit>..feature/<feature> -- docs/product
   docs/architecture/decisions`) and its open notices, and reflect them in
   what you write.
2. Write a session handoff (Tipo: Sesión) in docs/work/handoffs/ with
   docs/templates/handoff.md: done, pending and blockers, relevant context
   and one concrete next step.
3. Add a row to docs/work/metrics.md (docs/templates/metrics.md) for each task
   worked that /implement-task did not record.
   Check docs/work/project-context.md against what changed in the session
   (new documents, resolved questions, stack) and update it.
4. If a slice was closed:
   - Run the checks with the minimum runtime version the project declares
     (for example `engines`), unless CI already does. If it needs a download,
     ask first.
   - Update current-state.md, only with verified information. Write the slice
     as "se integra en la rama principal con este merge", without a planned
     date: the real date is the one of the merge. Do not edit roadmap.md
     (Product role): the product session moves the slice to "Completado".
   - Add the slice row to metrics.md.
   - Move lasting content from the slice's handoffs to current-state.md,
     testing.md or an ADR. Then move the handoffs to
     docs/work/handoffs/archive/<feature>/ (never delete them: other documents
     may cite their measurements and decisions) and update the references.
   - Check the notices of both roles for the slice: every one must be
     Aplicado or Descartado, or moved to the roadmap entry of a later slice
     (ask the product session through a notice). List the open ones for the
     human before closing.
5. Show the documentation diff and run /commit, so the product session can
   read it from the branch.
6. If a slice was closed, after the human approves integrating it
   (AGENTS.md section 7):
   - Tag it: `<feature>-spec` on the spec commit and `<feature>-done` on the
     last commit of the slice, so it can be analyzed after its branches go.
   - Delete feature/<feature> and its merged task branches with `git branch -d`.
   - Create docs/<feature>-done from the main branch for what changes after
     the merge: the merge date in current-state.md and metrics.md
     (implementation) and the roadmap (product, same branch). One
     `--ff-only` integration for both.
7. Never end a session without a documented next step.
