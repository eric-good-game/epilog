---
name: prepare-release
description: Prepares the changelog entry and the deployment checklist for a release. Use when closed slices are ready to deploy.
argument-hint: version
---

# Prepare release: $ARGUMENTS

1. If $ARGUMENTS is empty, propose the next version from CHANGELOG.md and ask
   the human to confirm it.
2. Collect the slices closed since the last release (current-state.md, roadmap.md).
3. Work on a release/<version> branch created from the main branch.
4. If docs/engineering/deployment.md does not exist, create it from
   docs/templates/deployment.md for this project and present it as a
   proposal: it is the first release.
5. Write the CHANGELOG.md entry with docs/templates/changelog.md and update
   the project version.
6. Prepare the deployment checklist from docs/engineering/deployment.md:
   migrations, data backup, artifact built from the tag, smoke test,
   observability (what is measured and where), rollback plan and hypotheses
   to observe.
7. Stop until the human approves. Then /commit, integration into the main
   branch (AGENTS.md section 7) and the tag `v<version>`, each with approval.
   Never deploy to production yourself.
