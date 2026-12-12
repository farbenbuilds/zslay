# Claude Code Guidance

`AGENTS.md` is the canonical repository guide for every coding agent, including
Claude Code. Read it before acting. This file must not restate or shadow those
rules; when the two disagree, `AGENTS.md` wins.

@AGENTS.md

## Claude Code Notes

- Claude Code project subagents live in `.claude/agents/` and are discovered
  automatically. The architect, `review`, and `reviewer` definitions are
  read-only; every definition inherits the parent model and preloads the project
  `graphify` skill.
- Use the plain role names from the `AGENT_DIRECTORY.md` roster, without a
  project prefix, and do not invent specialist agent names that are not present
  under `.opencode/agents/`, `.codex/agents/`, `.claude/agents/`, or
  `.agents/agents/`.
- Graphify is wired through `.claude/skills/graphify/`, the skill registration
  in `.claude/CLAUDE.md`, and the PreToolUse hooks in `.claude/settings.json`.
  Refresh the project integrations with
  `sh scripts/install_graphify_integrations.sh`.
- Do not commit, push, tag, or open a pull request unless the user explicitly
  asked for it.
