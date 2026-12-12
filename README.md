<div align="center">
  <img src="misc/zslay-banner.png" alt="zslay banner" />
</div>

# zslay - Zero-allocation, I/O-agnostic WebSocket framing library

`zslay` is a pure Zig (0.17.1) port of the C-based `wslay` library. It acts as a highly optimized, memory-safe, and I/O-agnostic core for parsing WebSocket (RFC 6455) frames.

## Why Zig 0.17.1?

Zig 0.17.1 brings a suite of powerful features perfectly suited for systems-level parsers:
- **Zero Hidden Control Flow:** Predictable performance with no hidden allocations or exceptions.
- **Memory Safety:** Built-in spatial safety and compile-time checks catch bounds and alignment errors early.
- **Fast Compilation & FFI:** Drop-in C ABI compatibility natively without overhead. It smoothly integrates with Node.js, Python, Rust, and others via C FFI.
- **Modern standard library:** Embraces the modern `std.Io` architecture while avoiding deprecated builtins, ensuring long-term stability.

## Data-Oriented Design (DOD)

This project strictly adheres to Data-Oriented Design principles to squeeze out maximum performance:
- **Zero-Allocation:** No dynamic memory allocation during standard parser execution. `zslay` utilizes bounded ring buffers and pre-allocated static contexts instead of heap allocators.
- **Cache-Efficient:** Eliminates pointer chasing. We use explicit integer indices for state tracking to maximize CPU L1/L2 cache locality.
- **Flat Layouts:** Heavy usage of `packed struct` mapped directly to hardware/protocol byte boundaries (e.g., `FrameHeader`).

## Functional Core, Imperative Shell

The core is organized as pure functions around explicit state:
- **Pure Transformations:** Encoding, decoding, length resolution, and XOR masking are stateless functions over caller-owned buffers with explicit error sets.
- **Explicit State:** The only mutable state lives in the caller-provided connection context and bounded queue. No globals, no hidden mutation, no dynamic dispatch.
- **Iterative Control Flow:** The RX/TX state machines use early returns and flat loops instead of recursion, keeping stack usage constant.
- **No Silent Fallbacks:** Invalid protocol input returns a typed error instead of a substituted default.

## Readable Type Model

Every public type is top-level, explicitly named, and free of nested or inferred type machinery:

- `ConnConfig` and `FrameNode` describe connection inputs and outgoing frames without nesting inside `Conn`.
- `DecodedHeader`, `FrameHeader`, and `MaskingKey` model wire data with fixed, protocol-defined widths.
- `FrameHeaderBuffer`, `MaxFrameHeaderLen`, and `MaskingKeyLen` replace magic numbers in buffer sizing.
- `FrameQueue` names the concrete bounded queue used by `Conn`, while `Queue(Element)` remains available for other element types.
- `RxAction`, `TxAction`, and `RxState` stay flat `u8`-backed enums driven by `switch`, never vtables.

Length fields use `_len` for byte counts and `_sent` for stream progress, so a field name alone tells you what it holds.

## An Improved RFC6455 Implementation

`zslay` is not just a port; it's an enhancement over traditional implementations:
- **Purely I/O-Agnostic:** It treats parsing as a pure data transformation engine. `zslay` does not touch network sockets. You feed it slices of raw bytes, and it yields structured events.
- **Memory Predictability:** By keeping state management outside the library and avoiding heap allocations entirely, `zslay` is completely deterministic in its memory usage.
- **Secure by Default:** Distributed artifacts are built with `ReleaseSafe`, so bounds-checking and the other safety checks remain enabled in release binaries. Malformed or malicious WebSocket payloads are rejected with typed errors.

## Getting Started

Development is strictly pinned using Nix to guarantee bit-for-bit reproducibility across all OS platforms. No global dependencies (like apt, brew, or npm) are required.

### Prerequisites
- Install Nix.
- Enable Nix Flakes.
- (Optional but recommended) Install direnv.

### Clone, Dev, and Build

**1. Clone the repository**
```bash
git clone https://github.com/farbenbuilds/zslay.git
cd zslay
```

**2. Enter the hermetic Nix environment**
*(Provides Zig 0.17.1 and all necessary tooling)*
```bash
nix develop
```
*Or, if you use direnv:*
```bash
direnv allow
```

**3. Install pre-commit hooks (Optional but recommended)**
```bash
pre-commit install
```

**4. Run native tests**
```bash
zig build test
```
*This runs the Debug and ReleaseSafe suites and also compiles, links, and runs the C11 ABI smoke test (`tests/c_api_smoke.c`) against the installed `zslay.h` and static library.*

**5. Run the in-process benchmark**
```bash
zig build bench -Doptimize=ReleaseFast
```

The benchmark prints JSON results for fixed WebSocket core operations: masked header encoding and decoding, 1 KiB payload masking, and receive state transitions. It reports median nanoseconds per operation and derived operations per second. See the [core benchmark contract](benchmarks/CONTRACT.md) for the cases and method.

**6. Run a network echo benchmark case**

Build and start the loopback server adapter in one shell:

```bash
zig build bench-echo -Doptimize=ReleaseFast
zig-out/bin/zslay-echo-server --port 9001
```

After it prints `READY 9001`, use another shell to run the independent Python client:

```bash
python3 scripts/benchmark_echo.py --port 9001 --connections 64 \
  --payload-size 1024 --duration 5 --warmup 1 --output echo.json
```

The [echo benchmark contract](benchmarks/ECHO_CONTRACT.md) defines the full 1/64-connection by 128/1024-byte matrix, validation, metrics, and automated history. The echo rates include local socket and client costs; compare them only with compatible echo results.

See the [benchmark results](https://github.com/farbenbuilds/zslay/tree/benchmark-data) for the latest core and echo measurements and recent runs. GitHub Actions generates that branch's README after scheduled and manually dispatched runs on `main`; its [core JSON](https://github.com/farbenbuilds/zslay/blob/benchmark-data/latest.json) and [echo JSON](https://github.com/farbenbuilds/zslay/blob/benchmark-data/echo/latest.json) retain the full samples and environment metadata.

**7. Format the code**
```bash
zig fmt .
```

### C API

Native Zig callers initialize `Conn` with a `ConnConfig` containing the endpoint role and frame/message limits. The static library installs `zslay.h`; C callers allocate connection and frame-node storage using the reported size and alignment, then provide the same mandatory configuration. Connection storage now includes a 4 KiB masked transmit scratch chunk, so always allocate from `zslay_conn_get_size()`.

`zslay_conn_recv` performs one bounded unit of work and returns `ZSLAY_PROGRESS` when the caller should invoke it again. The adapter stages up to one maximum header at a time, so a masked frame normally needs one header read plus one payload read instead of a separate read for every header piece. Payload callbacks are streaming chunks: use `payload_offset`, `frame_len`, and `end_of_frame` for boundaries; the WebSocket `fin` bit describes message fragmentation only.

`zslay_conn_send` also performs bounded work, with both callback and byte budgets. It returns `ZSLAY_PROGRESS` when a budget expires with frames remaining and `ZSLAY_OK` when the queue drains or the transport would block. If `zslay_conn_tx_pending` reports frames after `ZSLAY_OK`, wait for writability before calling send again. Use `zslay_conn_tx_pending` to decide when borrowed payload memory may be released. Ping and pong frames may preempt an unsent queue head; a frame that has started on the wire always finishes before queued control traffic.

`zslay_conn_reset` abandons partial receive state, including staged bytes and an active fragmented message, without touching the transport. Only reset at a frame boundary or when the connection is being discarded; unconsumed bytes cannot be resynchronized. `zslay_conn_reset_tx` drops queued transmit frames, open fragments, and the masked scratch chunk; `zslay_conn_deinit` retires the handle. All three return `ZSLAY_ERR_INVALID_ARGUMENT` for a null, misaligned, or stale handle and `ZSLAY_ERR_REENTRANT` from a callback.

Client connections must provide a cryptographically secure mask callback that fills all four requested bytes and returns zero; initialization fails without one, and initialization from a callback is rejected. Reserve at least one free transmit node for ping/pong traffic; a full ring returns `ZSLAY_ERR_QUEUE_FULL`. Queued transmit payloads remain borrowed until `zslay_conn_tx_pending` returns zero. Receive chunk pointers expire when the callback returns; copy the bytes before queueing a response. The same handle is not thread-safe, and callbacks must not re-enter `recv`, `send`, `reset`, `reset_tx`, `init`, or `deinit`; `on_frame` may call `prepare_frame` and `queue_frame`.

`prepare_frame` and `queue_frame` return `ZSLAY_ERR_INVALID_ARGUMENT` for invalid opcodes, mask direction, limits, or overlapping storage, `ZSLAY_ERR_PROTOCOL` for invalid close length/code, fragmented or oversized control frames, nonzero node progress, or invalid fragment state, and `ZSLAY_ERR_INVALID_UTF8` for a bad close reason. Node storage must not overlap the connection or an active queued slot, and payload storage must not overlap the connection, any transmit ring slot, or the node itself.

Close validation is available to both Zig and C callers through `validate_close_payload` and `zslay_validate_close_payload`: an empty payload is valid, a one-byte payload is rejected, the close code must be 1000-1003, 1007-1014, or 3000-4999, the reason must be valid UTF-8, and the payload must not exceed 125 bytes. Outbound close frames are validated before serialization.

## Negotiated RSV1

RSV1 support is opt-in and default-strict. Set `ConnConfig.allow_rsv1` only
after the WebSocket extension negotiation succeeds, then use
`decode_header_with_options`/`encode_header_with_options` with
`Rsv1Options{ .allow_rsv1 = true }` and `prepare_frame_with_options` with
`FrameOptions{ .rsv1 = true }`. `FrameNode.rsv1()` reads the bit back from the
serialized header.

RFC 7692 shape is enforced by `Conn`: RSV1 is valid only on the first text or
binary frame, fragmented or unfragmented. It is rejected on continuations,
control frames, a second data frame while a fragmented message is open, and any
connection that did not negotiate the extension. RSV2 and RSV3 are always
rejected. The existing strict functions remain strict wrappers.

The C API remains strict in 0.6.1. C ABI version 2 reflects the larger opaque
connection storage; there is no C RSV1 option or frame bit, and `FrameNode`
keeps its layout.

## AI Agent Workflows

Repository-specific sub-agents live in `.opencode/agents/`, `.codex/agents/`, `.claude/agents/`, and `.agents/agents/`, covering the parser, event loop, C ABI, Node-API bindings, tests, review, release, and documentation. The same plain role names are used in every client, with Codex underscore names such as `event_loop`, `c_abi`, and `node_api`; no name carries a project prefix. Each client loads shared skills from `.agents/skills/` plus its platform directory (`.opencode/skills/`, `.codex/skills/`, or `.claude/skills/`); agy loads the shared skills directly. Claude Code reads `.claude/agents/` automatically and loads `CLAUDE.md`, which imports `AGENTS.md`. Agents verify changes with `zig build test` and `zig fmt --check .`. Whole-codebase structural refactors use `untangle-codebase`; strict maintainability review uses `thermo-nuclear-code-quality-review`. Codebase questions query the local graphify graph when `graphify-out/graph.json` exists; refresh the OpenCode, Codex, Claude Code, and Antigravity integrations with `sh scripts/install_graphify_integrations.sh`. The roster, ownership map, and skill coverage are documented in [AGENT_DIRECTORY.md](AGENT_DIRECTORY.md).

## Credits

`zslay` is heavily inspired by and ported from the original C WebSocket library, [wslay](https://github.com/tatsuhiro-t/wslay), created by Tatsuhiro Tsujikawa. We extend our gratitude for their foundational work.

## uWebZockets

`zslay` is designed to be the foundational core of **[uWebZockets](https://github.com/farbenbuilds/uWebZockets)**, an implementation of the highly acclaimed `uWebSockets` library, fully written in pure Zig.
uWebZockets brings industry-leading concurrency and throughput to the Zig ecosystem, leveraging `zslay`'s zero-allocation protocol parsing at its heart.
