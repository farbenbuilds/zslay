# Repository Guidelines

## Project Structure & Module Organization

The public Zig API starts in `src/root.zig`. Keep protocol types and layouts in `src/types.zig`, pure header and masking operations in `src/frame.zig`, caller-backed collections in `src/queue.zig`, connection state in `src/event.zig`, and C ABI exports in `src/c_api.zig`. Tests live in `tests/main.zig` and the category files under `tests/`; the README banner is under `misc/`. Build configuration is in `build.zig`, `build.zig.zon`, and `flake.nix`. See `CODEBASE.md` for the full file map.

Core code must remain zero-allocation and I/O-agnostic. Use caller-provided buffers, flat data layouts, static dispatch, and explicit integer-backed FFI types. Do not add socket operations or heap allocators to parser paths.

## Functional Core

`src/frame.zig` must stay pure: given the same input it returns the same output and writes only into caller-owned buffers. All mutation lives in `src/queue.zig` and `src/event.Conn`, reached exclusively through caller-provided context pointers. Use flat iterative loops with early returns; recursion, dynamic dispatch, and silent fallbacks are prohibited. Invalid input returns a typed error instead of a substituted default.

Negotiated RSV1 remains opt-in and zero-allocation: default functions and `ConnConfig` stay strict; set `ConnConfig.allow_rsv1` only after extension negotiation; RSV1 is valid only on the first text or binary frame, never on continuations, controls, or a second data frame mid-fragment; RSV2 and RSV3 are always rejected.

## Sub-Agent Directory

`.agents/agents/`, `.opencode/agents/`, `.codex/agents/`, and `.claude/agents/`
provide matching specialized agents for parser, event-loop, c-abi, node-api,
testing, review, release, and docs work. All four provide an `architect` →
`developer` → `reviewer` → `integrator` team procedure. Codex also reads
`.codex/TEAM_WORKFLOW.md`. The names are the same in every client and never
carry a project prefix; Codex uses underscore names (`event_loop`, `c_abi`,
`node_api`). Read `AGENT_DIRECTORY.md` for the roster, ownership map, workflow,
and skill coverage. Each agent follows its listed skills and repository checks.
Keep one owner per pull request scope and hand cross-scope work to the owning
specialist. Claude Code loads `CLAUDE.md`, which imports this file, and reads
`.claude/agents/` automatically; treat all of these as one rule set.

## Optional Orca Orchestration

[Orca](https://www.skills.sh/stablyai/orca/orca-cli) is the supported
multi-agent control plane. Use it when the user asks for Orca workers, multiple
agents, worktrees, or supervised parallel work. Load the vendored `orca-cli` and
`orchestration` skills before dispatching.

Start with the version-matched guide and inspect the live roster:

```sh
orca --version
orca agent installed
orca agent list
orca orchestration run-current
```

Create a worktree or launch a worker with `orca worktree create --agent` or
`orca orchestration worker-start`, give each worker a self-contained scope,
exact paths, acceptance criteria, and verification commands, then read and wait
on its reported result. Keep the coordinator responsible for the final diff and
do not let two workers edit the same file. Use `orca orchestration send` for
follow-ups and `worker_done` for the final report. Do not stop Orca agents or
delete worktrees unless the user asked.

## Skills

Shared project skills live in `.agents/skills/` and are pinned by
`skills-lock.json`. Graphify has platform copies under `.opencode/skills/`,
`.codex/skills/`, `.claude/skills/`, and `.agents/skills/`, with the OpenCode
plugin at `.opencode/plugins/graphify.js`, the Codex hook at
`.codex/hooks.json`, the Claude Code hooks at `.claude/settings.json`, and the
Antigravity rules and workflow under `.agents/rules/` and `.agents/workflows/`.
Refresh them with `scripts/install_graphify_integrations.sh`; verify them with
`scripts/check_graphify_integrations.sh`. `SKILL.md` is the human-readable
catalog; `AGENT_DIRECTORY.md` is the source of truth for agent-to-skill
coverage.

- Zig work uses `zig-0-17`, `zig-best-practices`, `zig-testing`, and `zig-tiger-style`. The repository pins Zig 0.17.1 in `flake.nix` and `build.zig.zon`; apply the 0.17 guidance directly. Use TigerStyle for safety ideas such as entry assertions, bounded loops, and compile-time layout invariants, while keeping the repository's `snake_case` naming, 120-column limit, and ABI.
- Architecture and design work uses `improve-codebase-architecture`, `untangle-codebase`, `codebase-design`, `grilling`, `grill-me`, and `domain-modeling`. The architect is read-only; route implementation, report, and glossary/ADR writes to the developer or `docs`. The `untangle-codebase` copy removes `disable-model-invocation` so sub-agents can load it; test pruning stays opt-in and the test suite remains the refactor safety net.
- Review work uses `thermo-nuclear-code-quality-review` for strict maintainability findings and `untangle-codebase` for hidden-link, needless-link, surplus, and special-case findings in addition to the repository review checklist.
- Codebase questions use `graphify` before raw search when `graphify-out/graph.json` exists.
- Multi-agent orchestration uses the vendored `orca-cli` and `orchestration` skills only when the user explicitly asks for Orca; they never replace the ownership rules above. Re-vendor them with `orca skills get` when `orca --version` changes.

## Build, Test, and Development Commands

Enter the pinned Zig 0.17.1 environment before development:

```bash
nix develop                 # open the reproducible development shell
zig build                   # build the static library
zig build check             # compile and semantically check library and tests
zig build test              # run the Zig test suite
zig fmt --check .           # verify formatting without modifying files
pre-commit run --all-files  # run repository hooks manually
```

Use `zig fmt .` to apply formatting. Do not install project tools globally with `apt`, `brew`, or `npm`.

## Coding Style & Naming Conventions

Follow `zig fmt`: four-space indentation and a 120-character line limit. Use `snake_case` for files, functions, and variables; use `PascalCase` for types and type-level constants. Prefix exported C functions with `zslay_`. Prefer early returns, explicit error sets, shallow control flow, and sparse comments. Keep parser loops iterative with early returns rather than recursive. Do not use emojis in code, documentation, branches, or commits. Preserve ABI-safe pointer-plus-length boundaries instead of exposing Zig slices to C.

Define public types at file scope with explicit names. Extract repeated or inline type expressions into named aliases (for example `FrameHeaderBuffer`, `FrameQueue`, or C callback typedefs) instead of nesting types inside containers. Prefer `_len` for byte counts and `_sent` for stream progress over ambiguous names such as `extended_len` or `sent_header`.

## Testing Guidelines

Use Zig `test` blocks in the category files under `tests/`, named `<Area>: <behavior>`, such as `Frame: decode simple unmasked text frame`. Add focused regression tests for parser, queue, layout, masking, and state-machine changes. No numeric coverage target is defined; changed behavior must be exercised. Run `zig build test` before opening a pull request. RSV1 changes must cover default rejection, negotiated acceptance, continuation/control/second-data-frame rejection, queue revalidation, reset, and default-strict ABI behavior.

## Commit & Pull Request Guidelines

History follows conventional commits: `<type>(<scope>): <imperative subject>`, for example `fix(queue): handle wrapped tail index`. Common types are `feat`, `fix`, `perf`, `build`, `ci`, `docs`, `style`, `refactor`, and `test`. Keep subjects lowercase and omit the trailing period.

Pull requests must explain what changed and why, identify the change type, link issues with `Closes #123` when applicable, and confirm formatting and tests. Screenshots are only useful for documentation or branding changes with visible output.

Every pull request opened or updated must have an assignee and at least one existing, correct repository label; an unassigned or unlabeled pull request is not ready for review.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- Dirty graphify-out/ files are expected after hooks or incremental updates; dirty graph files are not a reason to skip graphify. Only skip graphify if the task is about stale or incorrect graph output, or the user explicitly says not to use it.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
