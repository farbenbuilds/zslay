# zslay test suite

The repository-root `tests/` tree holds the Zig test suite, the standalone
benchmark, and the C ABI smoke test. Production sources stay in `src/`; the
aggregator, shared helpers, and category files live here.

`tests/`, `benchmarks/`, and `scripts/` are repository-only and excluded from
the published package, so `zig build test`, `zig build bench`, and the
repository scripts require a full checkout rather than a `zig fetch` download.

## Layout

| File | Coverage |
| --- | --- |
| `main.zig` | Aggregator. Imports every category file at comptime so Zig discovers its tests, and forces semantic analysis of the public module with `refAllDecls`. |
| `support.zig` | Shared helpers `init_conn`, `init_conn_with_rsv1`, and `load_header`. |
| `types_tests.zig` | DOD memory layout, wire offsets, wire conversion, and named constants. |
| `queue_tests.zig` | Bounded ring buffer behavior and wrapped indices. |
| `frame_tests.zig` | Header encode/decode, masking, close validation, boundaries, and RSV1 frame gating. |
| `conn_tests.zig` | Receive/transmit state machine, accessors, fragmentation, ping priority, and RSV1 negotiation. |
| `event_tests.zig` | Transmit draining and message/control length boundaries. |
| `c_api_tests.zig` | C ABI handles, callbacks, budgets, reentrancy, and result codes. |
| `fuzz_tests.zig` | Fuzz and deterministic receive stress coverage. |
| `bench.zig` | Standalone in-process benchmark run with `zig build bench`. |
| `c_api_smoke.c` | C11 ABI smoke test compiled and linked against the installed `zslay.h` and static library by `zig build test`. |

## Aggregator rule

Tests are not discovered unless their file is analyzed as part of the test
module. Add every new category file to the `comptime` block in `main.zig`, and
keep the `refAllDecls(root)` comptime check in place. The aggregator block adds
no test of its own, so the suite stays at one reported test per category test.

## Commands

```sh
nix develop -c zig build test --summary all
nix develop -c zig build check
nix develop -c zig build bench -Doptimize=ReleaseFast
nix develop -c zig fmt --check .
```

Test names keep the `<Area>: <behavior>` convention, for example
`Frame: decode simple unmasked text frame`.
