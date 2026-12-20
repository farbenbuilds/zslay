# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-20T09:23:22Z](https://github.com/farbenbuilds/zslay/actions/runs/50606712381) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.05 | 953,879,907 |
| `header_decode_masked` | 8 | 9.03 | 110,792,644 |
| `payload_mask_1024b` | 1,024 | 22.86 | 43,752,436 |
| `conn_rx_state_128b` | 136 | 25.46 | 39,274,182 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-20T09:23:22Z](https://github.com/farbenbuilds/zslay/actions/runs/50606712381) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 8,996 | 111.19 | 155.28 | 171.83 |
| 1 | 1,024 | 5,694 | 176.85 | 223.46 | 244.95 |
| 64 | 128 | 14,727 | 4,272.95 | 5,133.53 | 5,555.84 |
| 64 | 1,024 | 7,159 | 8,516.80 | 8,724.87 | 9,020.74 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-20T09:23:22Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50606712381-1-71f612b76a17.json) | [JSON](echo/records/2026/50606712381-1-71f612b76a17.json) |
| 2026-12-19T09:12:05Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50469050750-1-71f612b76a17.json) | [JSON](echo/records/2026/50469050750-1-71f612b76a17.json) |
| 2026-12-18T09:35:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50266963034-1-71f612b76a17.json) | [JSON](echo/records/2026/50266963034-1-71f612b76a17.json) |
| 2026-12-17T09:48:20Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50023766025-1-71f612b76a17.json) | [JSON](echo/records/2026/50023766025-1-71f612b76a17.json) |
| 2026-12-16T14:22:24Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49817983520-1-71f612b76a17.json) | [JSON](echo/records/2026/49817983520-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
