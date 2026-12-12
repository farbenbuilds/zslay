# zslay - Agent Directory

Ownership map and review workflow for coding agents. `AGENTS.md` is the
canonical rule set; this document assigns scopes and describes handoffs.

Matching definitions exist for every role:

| Path | Purpose |
| --- | --- |
| `.agents/agents/<name>.md` | agy agent definitions. |
| `.opencode/agents/<name>.md` | OpenCode specialist definitions. |
| `.opencode/agents/team/<name>.md` | OpenCode architect, developer, reviewer, and integrator roles. |
| `.codex/agents/<name>.toml` | Codex project agents. |
| `.claude/agents/<name>.md` | Claude Code project subagents. |
| `.codex/TEAM_WORKFLOW.md` | Codex team procedure and handoff contract. |
| `.codex/config.toml` | Codex multi-agent configuration. |
| `.agents/skills/<name>/SKILL.md` | Shared upstream skill pack pinned in `skills-lock.json`, locally vendored Orca skills recorded there by hash, and the installer-managed Antigravity graphify copy. |
| `.opencode/skills/graphify/` | Graphify skill for OpenCode. |
| `.opencode/plugins/graphify.js` | OpenCode graph reminder plugin. |
| `.codex/skills/graphify/` | Graphify skill for Codex. |
| `.codex/hooks.json` | Codex graphify hook. |
| `.claude/skills/graphify/` | Graphify skill for Claude Code. |
| `.claude/settings.json` | Claude Code graphify PreToolUse hooks. |
| `.claude/CLAUDE.md` | Claude Code project skill registration. |
| `.agents/skills/graphify/` | Graphify skill for Google Antigravity. |
| `.agents/rules/graphify.md` | Antigravity always-on graphify rule. |
| `.agents/workflows/graphify.md` | Antigravity graphify workflow. |
| `scripts/install_graphify_integrations.sh` | Refresh all four project-scoped integrations. |
| `scripts/check_graphify_integrations.sh` | Verify integration files and version parity. |
| `AGENTS.md`, `CLAUDE.md` | Canonical agent rules and the Claude Code entry point. |
| `SKILL.md` | Human-readable skill summary. |

The names are the same in every client: `architect`, `developer`, `reviewer`,
`integrator`, `parser`, `event-loop`, `c-abi`, `node-api`, `testing`, `review`,
`release`, and `docs`. They never carry a project prefix. Codex uses the
underscore equivalents `event_loop`, `c_abi`, and `node_api`.

Claude Code reads `.claude/agents/<name>.md` automatically. The `architect`,
`review`, and `reviewer` roles restrict `tools` to `Read`, `Grep`, `Glob`, and
`Bash`; every definition uses `model: inherit` and preloads the project
`graphify` skill.

## Roster

| Agent | Area | Owned paths |
| --- | --- | --- |
| `parser` | Pure parser core | `src/types.zig`, `src/frame.zig`, `src/queue.zig` |
| `event-loop` | RX/TX state machine | `src/event.zig` |
| `c-abi` | C ABI surface | `src/c_api.zig`, `include/zslay.h` |
| `node-api` | Node-API bindings | `bindings/node/` |
| `testing` | Test suite | `tests/main.zig` and `tests/*_tests.zig` |
| `review` | Read-only review | any changed file |
| `release` | Build, packaging, CI | `build.zig`, `build.zig.zon`, `flake.nix`, `flake.lock`, `.github/workflows/`, `.pre-commit-config.yaml` |
| `docs` | Human and agent documentation | root `*.md`, `.github/*.md`, `.github/ISSUE_TEMPLATE/`, `CHANGELOG.md` |
| `architect` | Read-only planning and routing | affected paths |
| `developer` | Implementation coordination | specialist-owned paths |
| `reviewer` | Read-only quality gate | any changed file |
| `integrator` | Findings, final diff, verification | affected paths through owners |

All twelve roles exist for every client. The eight specialists are parser,
event-loop, c-abi, node-api, testing, review, release, and docs; the four
workflow roles are architect, developer, reviewer, and integrator. OpenCode
keeps the specialists under `.opencode/agents/` and the workflow roles under
`.opencode/agents/team/`; `.agents/agents/`, `.codex/agents/`, and
`.claude/agents/` each hold all twelve.

## Delivery Rules

1. Follow architect -> developer -> reviewer -> integrator for multi-part work.
2. Keep one owner per pull request scope and one writer per file.
3. The architect is read-only and produces scope, owners, acceptance criteria,
   risks, and checks.
4. The developer reports changed files, behavior covered, commands actually run,
   and unresolved risks. Never claim an unrun check passed.
5. The reviewer is read-only and reports severity-ranked findings with file and
   line references.
6. The integrator routes findings to owners, re-reviews changed areas, and
   verifies the final combined diff.
7. Cross-scope changes are handed to the owning agent instead of edited in the
   same pass. A C export requested by node-api is implemented by c-abi first;
   parser semantics and event transitions stay with their owners.
8. Route architecture sweeps through the architect with
   `improve-codebase-architecture`, `codebase-design`, and `grilling`; route
   whole-codebase structural refactors through `untangle-codebase`; route strict
   maintainability review through `review` or `reviewer` with
   `thermo-nuclear-code-quality-review`. The architect is read-only:
   implementation, report, and domain-document writes go to the developer or
   `docs`.
9. No agent commits, pushes, tags, or opens a pull request unless the user
   explicitly asked.
10. Every opened or updated pull request must have an assignee and at least one
    existing repository label; an unassigned or unlabeled pull request is not
    ready for review. Documentation work does not apply labels itself, but the
    pull request owner or orchestrator must still ensure both exist.

## Required Checks

Documentation and environment changes:

```sh
nix flake check
pre-commit run --all-files
```

Implementation changes also require:

```sh
zig fmt --check .
zig build check
zig build test --summary all
```

## Skill Coverage

`zig-0-17` is the active toolchain guidance. The repository pins Zig 0.17.1 in
`flake.nix` and `build.zig.zon`; use 0.17 APIs directly.
`zig-tiger-style` adds TigerBeetle-style safety and performance guidance; apply
its safety ideas without changing the repository's `snake_case` naming, public
API, C ABI, or zero-allocation design.

| Skill | Loaded by |
| --- | --- |
| `zslay-style` | parser, event-loop, c-abi, testing, review, architect, reviewer, integrator |
| `zslay-dod` | parser, event-loop, testing, review, reviewer |
| `zslay-c-ffi` | c-abi, node-api, review, reviewer |
| `wslay-porting` | parser |
| `zig-0-17` | parser, event-loop, c-abi, node-api, testing |
| `zig-best-practices` | parser, event-loop, c-abi, node-api, testing |
| `zig-tiger-style` | parser, event-loop, c-abi, node-api, testing, review, architect, developer, reviewer, integrator |
| `zig-testing` | testing |
| `nix-best-practices` | node-api, release |
| `nix-hermetic` | node-api, release |
| `Pragmatic Functional Programming` | parser, event-loop, review, architect, reviewer |
| `caveman` | docs |
| `ponytail` | review, release, docs, architect, developer, reviewer, integrator |
| `context7` | node-api, docs |
| `orca-cli`, `orchestration` | architect, developer, integrator |
| `dod` | parser, event-loop |
| `github-git` | review, release, docs, developer, reviewer, integrator |
| `graphify` | every code-exploration role |
| `improve-codebase-architecture` | architect |
| `codebase-design` | review, architect, developer, reviewer, integrator |
| `grilling` | architect |
| `grill-me` | architect |
| `domain-modeling` | docs |
| `thermo-nuclear-code-quality-review` | review, reviewer |
| `untangle-codebase` | review, architect, developer, reviewer, integrator |

`grill-me` delegates to `grilling`. `improve-codebase-architecture` uses
`codebase-design`, `grilling`, and `domain-modeling`; the read-only architect
runs only the exploration and grilling phases and hands report or domain-doc
writes to the developer or `docs`. The architecture and strict-review skills are
model-invocable so sub-agents can load them; a future `npx skills update` may
restore the upstream `disable-model-invocation` flag and the OpenAI manifest
policy.

`untangle-codebase` carries its own local frontmatter override that removes
`disable-model-invocation`; reapply it after `npx skills update`. The repository
applies the core untangle pass plus comment cleanup and keeps test pruning
opt-in because the suite is the regression safety net. The read-only architect
uses the problem-listing and redesign phases only; implementation belongs to the
developer and specialists.

`zig-tiger-style` carries a local zslay override for naming and formatting;
reapply it if `npx skills update` restores the upstream file.

## Orca Skill Notes

`orca-cli` and `orchestration` are vendored with `orca skills get` from Orca
1.4.295 and pinned in `skills-lock.json`. Re-vendor both whenever
`orca --version` changes; do not hand-edit their `SKILL.md` files. They apply
only when the user asks for Orca orchestration and never replace the ownership
rules above.

## graphify

When `graphify-out/graph.json` exists, codebase questions start with
`graphify query "<question>"` before broad grep or source reads. Use
`graphify path` and `graphify explain` for relationships and concepts, and
`graphify affected` and `graphify god-nodes` for impact and hubs. Every
architect, developer, reviewer, and integrator handoff carries that rule.
Refresh with `graphify update .` after code changes. `graphify-out/` is
generated and gitignored.

Graphify is installed for OpenCode, Codex, Claude Code, and Google Antigravity
under their platform skill and instruction surfaces. OpenCode loads the plugin,
Codex and Claude Code run their hook entries, and Antigravity reads the
always-on rule and workflow. Every agent definition loads `graphify` and must
pass the graph-first rule into subagent prompts. Refresh with
`scripts/install_graphify_integrations.sh` and verify with
`scripts/check_graphify_integrations.sh`.

## Adding or Changing an Agent

1. Add the OpenCode Markdown definition in `.opencode/agents/`, the Codex TOML
   definition in `.codex/agents/`, the agy Markdown definition in
   `.agents/agents/`, and the Claude Code Markdown definition in
   `.claude/agents/`, each with the native required fields and matching
   ownership guidance.
2. List the exact existing skills and keep the scope disjoint from existing
   specialists.
3. Install new shared skills with `npx skills add` so `.agents/skills/` and
   `skills-lock.json` stay in sync. Keep graphify copies out of the project lock;
   the installer version-stamps them.
4. Update the layout, roster, and skill coverage tables here and the summary in
   `SKILL.md`.
5. Run `sh scripts/check_graphify_integrations.sh` and
   `pre-commit run --all-files`, then restart the relevant client so it reloads
   configuration.
