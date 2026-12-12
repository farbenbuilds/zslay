# zslay - Skill Guide

This document summarizes the skills vendored for the `zslay` project (version
0.5.0). `AGENT_DIRECTORY.md` owns the roster and scope assignments;
`skills-lock.json` pins the installed skills.

## Core Project Guidance

- **Repository rules**: `AGENTS.md` is canonical. `CLAUDE.md` imports it for
  Claude Code.
- **Architecture**: `CODEBASE.md` maps the zero-allocation parser, state
  machine, C ABI, and test tree.
- **Style**: `CODING_CONVENTION.md` defines Zig 0.17.1 style, naming, purity,
  allocation, error, and test rules.
- **Workflow**: `AGENT_DIRECTORY.md` defines ownership and the
  architect -> developer -> reviewer -> integrator sequence.
- **Delivery**: `CONTRIBUTE.md` and `CI_CD_PIPELINE.md` define checks, commits,
  and release expectations.

## Core Project Skills

- **zslay-c-ffi**: C ABI and FFI boundary rules for `src/c_api.zig` and
  FFI-facing types in `src/types.zig`.
- **zslay-dod**: Data-oriented design constraints for core parser logic,
  structs, and state machines.
- **zslay-style**: Linux Kernel Zig style for writing, formatting, and
  refactoring code.
- **wslay-porting**: Porting and optimization guidance for the original wslay C
  implementation.

## Zig and Systems Skills

- **zig-0-17**: Zig 0.17.1 API guidance and porting notes for
  `@backingInt`/`@fromBackingInt`, `SafeAllocator`, Struct-of-Arrays reflection,
  and the build system split. The repository pins Zig 0.17.1 in `flake.nix` and
  `build.zig.zon`; apply this skill directly.
- **zig-best-practices**: Reading and writing Zig files (`.zig`, `build.zig`,
  `build.zig.zon`).
- **zig-tiger-style**: TigerStyle safety, performance, and naming guidance
  distilled from TigerBeetle. Use it for assertions, bounded loops, explicit
  control flow, memory layout, and compile-time invariants. Apply the safety
  ideas while keeping the repository's `snake_case` naming and ABI conventions.
- **zig-testing**: Test authoring, test allocators, filters, compile-time tests,
  and fuzz testing.
- **nix-best-practices**: Nix flakes, overlays, `shell.nix`, and `flake.nix`
  work.
- **nix-hermetic**: Hermetic build and CI constraints for the zslay project.
- **Pragmatic Functional Programming**: Pure transforms, explicit state, and
  narrow mutation for the parser and state machine.

## Architecture and Review Skills

- **improve-codebase-architecture**: Scan the codebase for deepening
  opportunities and present a visual HTML report. Uses `codebase-design`,
  `grilling`, and `domain-modeling`.
- **untangle-codebase**: Untangle the codebase in one pass by listing hidden
  links, needless links, surplus, and special cases, redesigning from first
  principles, then refactoring and rechecking. Use for whole-codebase
  structural refactors; comment cleanup is in scope and test pruning stays
  opt-in.
- **codebase-design**: Shared deep-module vocabulary for interfaces, seams,
  adapters, leverage, and locality.
- **grilling**: Relentless design-tree interview that stress-tests a plan or
  decision.
- **grill-me**: Short user-facing trigger that delegates to `grilling`.
- **domain-modeling**: Maintain `GLOSSARY.md` and ADRs while domain decisions
  crystallize. The `docs` agent owns those writes.
- **thermo-nuclear-code-quality-review**: Strict maintainability review for
  abstraction quality, file growth, and spaghetti-condition growth.
- **ponytail**: YAGNI and minimal-solution enforcement.
- **caveman**: Terse, token-efficient prose.
- **context7**: Retrieve current external library and API documentation.
- **github-git**: Git and GitHub workflow rules, including conventional commits
  and pre-push checks.

## Orca Skills

- **orca-cli**: Operate Orca worktrees, terminals, agent launches, and the
  embedded browser through `orca`.
- **orchestration**: Run supervised Orca workers with tasks, dispatches,
  ask/reply, and worker reports. Use it for multi-agent work.

Both are vendored with `orca skills get` from Orca 1.4.295 and pinned in
`skills-lock.json`. Re-vendor them whenever `orca --version` changes; their
`PROJECT.md` note records the source version.

## Agent Definitions

The same twelve plain role names are defined for every client: `architect`,
`developer`, `reviewer`, `integrator`, `parser`, `event-loop`, `c-abi`,
`node-api`, `testing`, `review`, `release`, and `docs`.

- `.agents/agents/<name>.md` is the agy definition.
- `.opencode/agents/<name>.md` is the OpenCode specialist definition, with team
  roles under `.opencode/agents/team/`.
- `.codex/agents/<name>.toml` is the Codex definition, with the shared procedure
  in `.codex/TEAM_WORKFLOW.md`. Codex uses underscore names (`event_loop`,
  `c_abi`, `node_api`).
- `.claude/agents/<name>.md` is the Claude Code subagent definition. Read-only
  roles restrict `tools` to `Read`, `Grep`, `Glob`, and `Bash`; every definition
  uses `model: inherit` and preloads the project `graphify` skill.

No role carries a project prefix. `AGENT_DIRECTORY.md` owns the roster,
ownership boundaries, and skill coverage.

| Agent | Area | Skills |
| --- | --- | --- |
| `parser` | Pure parser core (`src/types.zig`, `src/frame.zig`, `src/queue.zig`) | zslay-style, zslay-dod, dod, wslay-porting, Pragmatic Functional Programming, zig-0-17, zig-best-practices, zig-tiger-style, graphify |
| `event-loop` | RX/TX state machine (`src/event.zig`) | zslay-style, zslay-dod, dod, Pragmatic Functional Programming, zig-0-17, zig-best-practices, zig-tiger-style, graphify |
| `c-abi` | C exports and header (`src/c_api.zig`, `include/zslay.h`) | zslay-c-ffi, zslay-style, zig-0-17, zig-best-practices, zig-tiger-style, graphify |
| `node-api` | Node-API bindings (`bindings/node/`) | zslay-c-ffi, nix-hermetic, nix-best-practices, zig-0-17, zig-best-practices, zig-tiger-style, context7, graphify |
| `testing` | Test suite (`tests/`) | zig-testing, zslay-style, zslay-dod, zig-0-17, zig-best-practices, zig-tiger-style, graphify |
| `review` | Read-only review of changed files | zslay-style, zslay-dod, zslay-c-ffi, Pragmatic Functional Programming, ponytail, github-git, thermo-nuclear-code-quality-review, untangle-codebase, codebase-design, zig-tiger-style, graphify |
| `release` | Build, packaging, CI (`build.zig`, `flake.nix`, `.github/`) | nix-hermetic, nix-best-practices, github-git, ponytail, graphify |
| `docs` | Documentation (root `*.md` guides) | github-git, caveman, ponytail, context7, domain-modeling, graphify |
| `architect` | Read-only planning and ownership routing | Pragmatic Functional Programming, ponytail, zslay-style, improve-codebase-architecture, untangle-codebase, codebase-design, grilling, grill-me, zig-tiger-style, orca-cli, orchestration, graphify |
| `developer` | Implementation coordination | matched specialist skills, codebase-design, untangle-codebase, zig-tiger-style, orca-cli, orchestration, graphify |
| `reviewer` | Read-only quality gate | zslay-style, zslay-dod, zslay-c-ffi, Pragmatic Functional Programming, ponytail, github-git, thermo-nuclear-code-quality-review, untangle-codebase, codebase-design, zig-tiger-style, graphify |
| `integrator` | Resolve findings and final verification | github-git, ponytail, zslay-style, codebase-design, untangle-codebase, zig-tiger-style, orca-cli, orchestration, graphify |

The coordinated team follows `architect` -> `developer` -> `reviewer` ->
`integrator`. The architect plans and routes work; the developer coordinates
the existing specialist agents; the reviewer is read-only; the integrator
resolves findings through file owners and checks the final diff.

## Skill Locations and Dependencies

- Shared project skills live in `.agents/skills/` and are recorded in
  `skills-lock.json`; the Antigravity graphify copy also lives there.
- Graphify is installed for OpenCode at `.opencode/skills/graphify/` with the
  reminder plugin at `.opencode/plugins/graphify.js`, for Codex at
  `.codex/skills/graphify/` with `.codex/hooks.json`, for Claude Code at
  `.claude/skills/graphify/` with `.claude/settings.json` hooks, and for Google
  Antigravity at `.agents/skills/graphify/` with `.agents/rules/graphify.md` and
  `.agents/workflows/graphify.md`. Every agent definition loads `graphify`.
- Refresh the four integrations with `sh scripts/install_graphify_integrations.sh`
  and verify them with `sh scripts/check_graphify_integrations.sh`. Install
  graphify as a host tool first with `uv tool install graphifyy`.
- `grill-me` delegates to `grilling`. `improve-codebase-architecture` depends on
  `codebase-design`, `grilling`, and `domain-modeling`; the read-only architect
  uses only the exploration and grilling phases and hands report or domain-doc
  writes to the developer or `docs`.
- The architecture and strict-review skills are model-invocable so sub-agents
  can load them. The local edits remove `disable-model-invocation` and the
  companion OpenAI manifest policy; a future `npx skills update` may restore
  both, so recheck the frontmatter and `agents/openai.yaml` files.
- `untangle-codebase` carries its own local frontmatter override that removes
  `disable-model-invocation`; reapply it after `npx skills update`. The
  repository applies the core untangle pass plus comment cleanup and keeps test
  pruning opt-in. The read-only architect uses the problem-listing and redesign
  phases only; implementation belongs to the developer and specialists.
- `zig-tiger-style` carries a local zslay override that keeps `snake_case`, the
  120-column limit, and the C ABI. Reapply that override after an upstream
  `npx skills update`.

## graphify

When `graphify-out/graph.json` exists, query it before broad source reads:

```sh
graphify query "<question>"
graphify path "<A>" "<B>"
graphify explain "<concept>"
graphify affected "<node>"
graphify god-nodes
graphify update .
```

Pass the graph-first rule into every subagent prompt. `graphify-out/` is
generated and gitignored. Do not edit or commit it by hand.

## Adding a Skill or Agent

1. Add the skill under `.agents/skills/<name>/SKILL.md` and pin it in
   `skills-lock.json`.
2. Add any platform-specific copy only where the client requires it.
3. Add the matching definition under `.opencode/agents/`, `.codex/agents/`,
   `.claude/agents/`, or `.agents/agents/`.
4. Update `AGENT_DIRECTORY.md` and this file in the same change.
5. Do not list a skill or agent that is not present in the repository.
