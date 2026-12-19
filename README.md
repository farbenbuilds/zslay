# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-19T09:12:05Z](https://github.com/farbenbuilds/zslay/actions/runs/50469050750) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.66 | 1,510,117,789 |
| `header_decode_masked` | 8 | 3.84 | 260,457,363 |
| `payload_mask_1024b` | 1,024 | 14.85 | 67,355,897 |
| `conn_rx_state_128b` | 136 | 12.31 | 81,259,985 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-19T09:12:05Z](https://github.com/farbenbuilds/zslay/actions/runs/50469050750) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 19,250 | 49.23 | 56.26 | 63.97 |
| 1 | 1,024 | 11,955 | 78.41 | 90.94 | 102.99 |
| 64 | 128 | 30,416 | 2,089.82 | 2,178.06 | 2,707.45 |
| 64 | 1,024 | 15,205 | 4,018.65 | 4,203.54 | 5,318.65 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-19T09:12:05Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50469050750-1-71f612b76a17.json) | [JSON](echo/records/2026/50469050750-1-71f612b76a17.json) |
| 2026-12-18T09:35:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50266963034-1-71f612b76a17.json) | [JSON](echo/records/2026/50266963034-1-71f612b76a17.json) |
| 2026-12-17T09:48:20Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50023766025-1-71f612b76a17.json) | [JSON](echo/records/2026/50023766025-1-71f612b76a17.json) |
| 2026-12-16T14:22:24Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49817983520-1-71f612b76a17.json) | [JSON](echo/records/2026/49817983520-1-71f612b76a17.json) |
| 2026-12-15T23:03:04Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49669133148-1-71f612b76a17.json) | [JSON](echo/records/2026/49669133148-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
