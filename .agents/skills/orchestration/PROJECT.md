# orchestration project note

Vendored with `orca skills get orchestration` from Orca **1.4.295** (the
version reported by `orca --version` when this copy was taken).

Source: https://www.skills.sh/stablyai/orca/orca-cli
Upstream repository path: `skill-guides/orchestration.md` in `stablyai/orca`.

The guide is version-matched to the installed Orca executable, so re-vendor it
whenever `orca --version` changes. Do not hand-edit `SKILL.md`. Multi-agent
work in this repository uses Orca worktrees, Orca agent launches, and
`orca orchestration`; the role definitions stay in `.opencode/agents/`,
`.codex/agents/`, `.claude/agents/`, and `.agents/agents/`, and `AGENTS.md`
owns the workflow sequence.
