# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-18T09:35:09Z](https://github.com/farbenbuilds/zslay/actions/runs/50266963034) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.05 | 953,870,808 |
| `header_decode_masked` | 8 | 9.08 | 110,103,420 |
| `payload_mask_1024b` | 1,024 | 22.41 | 44,614,017 |
| `conn_rx_state_128b` | 136 | 25.53 | 39,176,065 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-18T09:35:09Z](https://github.com/farbenbuilds/zslay/actions/runs/50266963034) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 9,758 | 91.73 | 142.38 | 164.43 |
| 1 | 1,024 | 5,847 | 153.87 | 204.85 | 225.41 |
| 64 | 128 | 16,474 | 3,881.52 | 3,996.46 | 4,890.57 |
| 64 | 1,024 | 7,660 | 7,967.62 | 8,232.06 | 8,556.19 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-18T09:35:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50266963034-1-71f612b76a17.json) | [JSON](echo/records/2026/50266963034-1-71f612b76a17.json) |
| 2026-12-17T09:48:20Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50023766025-1-71f612b76a17.json) | [JSON](echo/records/2026/50023766025-1-71f612b76a17.json) |
| 2026-12-16T14:22:24Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49817983520-1-71f612b76a17.json) | [JSON](echo/records/2026/49817983520-1-71f612b76a17.json) |
| 2026-12-15T23:03:04Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49669133148-1-71f612b76a17.json) | [JSON](echo/records/2026/49669133148-1-71f612b76a17.json) |
| 2026-12-14T19:11:11Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49368679806-1-71f612b76a17.json) | [JSON](echo/records/2026/49368679806-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
