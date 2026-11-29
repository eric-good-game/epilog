#!/usr/bin/env bash
# PreToolUse hook: enforces file ownership between the Product and the
# Implementation sessions (see .claude/product/role.md, "File Ownership").
#   AI_ROLE=product -> deny writes and commits outside Product/Shared files.
#   otherwise       -> ask before writing Product files.
# Requires jq.
set -euo pipefail

input="$(cat)"
role="${AI_ROLE:-implementation}"
tool="$(jq -r '.tool_name // empty' <<<"$input")"
cwd="$(jq -r '.cwd // empty' <<<"$input")"
[ -n "$cwd" ] || cwd="$PWD"
root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || true)"

# Ownership of a repo-relative path: product | shared | implementation
owner() {
  case "$1" in
    docs/product/vision.md|docs/product/roadmap.md|docs/product/features/*|docs/product/notices/*) echo product ;;
    docs/product/glossary.md|docs/architecture/decisions/*) echo shared ;;
    *) echo implementation ;;
  esac
}

# Resolve symlinks in the existing part of a path (the file may not exist yet)
physical() {
  local p="$1" rest=""
  while [ ! -d "$p" ] && [ "$p" != / ]; do
    rest="/$(basename "$p")$rest"
    p="$(dirname "$p")"
  done
  printf '%s%s\n' "$(cd "$p" && pwd -P)" "$rest"
}

decide() { # $1 = deny|ask, $2 = reason
  jq -n --arg d "$1" --arg r "$2" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: $d, permissionDecisionReason: $r}}'
  exit 0
}

case "$tool" in
  Edit|Write|NotebookEdit)
    path="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")"
    [ -n "$path" ] && [ -n "$root" ] || exit 0
    case "$path" in /*) ;; *) path="$cwd/$path" ;; esac
    path="$(physical "$path")"  # git reports the root with symlinks resolved
    case "$path" in "$root"/*) rel="${path#"$root"/}" ;; *) exit 0 ;; esac  # outside the repo
    o="$(owner "$rel")"
    if [ "$role" = product ] && [ "$o" = implementation ]; then
      decide deny "Product session cannot modify $rel (owned by implementation). Report the change for the implementation session instead."
    fi
    if [ "$role" != product ] && [ "$o" = product ]; then
      decide ask "$rel is owned by the Product role. Confirm this change from the implementation session is intended."
    fi
    ;;
  Bash)
    [ "$role" = product ] && [ -n "$root" ] || exit 0
    cmd="$(jq -r '.tool_input.command // empty' <<<"$input")"
    grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+commit' <<<"$cmd" || exit 0
    files="$(git -C "$cwd" diff --cached --name-only)"
    # `git commit -a` / `-am` also commits modified tracked files
    if grep -Eq 'commit([[:space:]]+[^;&|]*)?[[:space:]]-[a-zA-Z]*a|--all' <<<"$cmd"; then
      files="$files"$'\n'"$(git -C "$cwd" diff --name-only)"
    fi
    bad=""
    while IFS= read -r f; do
      [ -n "$f" ] && [ "$(owner "$f")" = implementation ] && bad="$bad $f"
    done <<<"$files"
    [ -z "$bad" ] || decide deny "Product session cannot commit implementation files:$bad. Unstage them (git restore --staged <file>)."
    ;;
esac
exit 0
