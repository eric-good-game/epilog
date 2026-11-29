@AGENTS.md

# Claude Code
- Subagents: .claude/agents/ (code-explorer, software-architect, implementer,
  qa-engineer, code-reviewer).
- Implementation skills: /bootstrap-context, /plan-feature, /implement-task,
  /review-code, /prepare-release, /close-session, /commit.
- Product skills (product session only, scripts/product-session.sh):
  /discovery, /spec, /adr, /learning, /review-plan, /review-progress.
  Subagent: plan-reviewer.
- Model (full ID) and effort (low to high) are set per subagent; xhigh or max
  only with human approval (AGENTS.md section 4). Do not set
  CLAUDE_CODE_EFFORT_LEVEL.
