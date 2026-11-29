#!/usr/bin/env bash
# Opens the Product session in its own git worktree, separate from the
# implementation checkout, and launches Claude Code with the Product role
# (.claude/product/role.md) appended to the default system prompt.
# Usage: scripts/product-session.sh [extra claude args]
# Override the location with PRODUCT_WORKTREE=/path.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
# Run from the main checkout, not from a linked worktree
common="$(cd "$(git rev-parse --git-common-dir)" && pwd)"
main_root="$(dirname "$common")"
worktree="${PRODUCT_WORKTREE:-$(dirname "$main_root")/$(basename "$main_root")-product}"

main_branch="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##' || true)"
if [ -z "$main_branch" ]; then
  for b in main master; do
    git show-ref --verify --quiet "refs/heads/$b" && main_branch="$b" && break
  done
fi
[ -n "$main_branch" ] || { echo "Cannot detect the main branch; set it in docs/work/project-context.md" >&2; exit 1; }

if [ ! -d "$worktree" ]; then
  echo "Creating product worktree at $worktree (detached at $main_branch)"
  git -C "$root" worktree add --detach "$worktree" "$main_branch"
fi

cd "$worktree"
if [ -z "$(git status --porcelain)" ] && [ -z "$(git symbolic-ref -q HEAD || true)" ]; then
  # Clean and at rest: move to the latest main branch commit
  git switch --quiet --detach "$main_branch"
fi
echo "Product session: $worktree ($(git symbolic-ref -q --short HEAD || echo "detached at $(git rev-parse --short HEAD)"))"

export AI_ROLE=product
exec claude --name "$(basename "$main_root")-product" --append-system-prompt "$(cat .claude/product/role.md)" "$@"
