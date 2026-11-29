---
name: commit
description: Groups changes into logical commits with Conventional Commits and integrates task branches into the slice branch. Runs in the active session because it needs its context.
---

# Commit

1. Run git status and git diff. Group changes into logical commits
   (for example: code of the task, tests, documentation).
2. Check that no secret, .env file, key or sensitive file is included.
   If one is, stop and report.
3. Write messages in Conventional Commits, in English, with the task ID when
   the change belongs to a task: `feat(<slice>): <what> [T-02]`, `fix(...)`,
   `test(...)`, `docs(...)`. Outside a task, omit the ID.
   Explain why, not only what, using the session context.
4. Show the proposed commits and wait for explicit approval.
5. Never commit on the main branch. Outside a slice use a docs/<topic> or
   chore/<topic> branch (AGENTS.md section 7).
6. Commit. Push only if the branch tracks a remote.
7. On a task branch: after approval, merge it into the slice branch with
   `git merge --no-ff`, then propose deleting the task branch with
   `git branch -d`.
8. Release the branch: `git switch --detach`.
