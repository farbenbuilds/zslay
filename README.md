# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-27T10:18:51Z](https://github.com/farbenbuilds/zslay/actions/runs/52093251963) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.61 | 619,057,052 |
| `header_decode_masked` | 8 | 8.15 | 122,713,841 |
| `payload_mask_1024b` | 1,024 | 24.74 | 40,413,576 |
| `conn_rx_state_128b` | 136 | 18.86 | 53,024,350 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-27T10:18:51Z](https://github.com/farbenbuilds/zslay/actions/runs/52093251963) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,500 | 76.47 | 92.43 | 109.36 |
| 1 | 1,024 | 8,048 | 123.58 | 146.80 | 162.88 |
| 64 | 128 | 22,160 | 2,850.68 | 2,899.76 | 3,097.21 |
| 64 | 1,024 | 10,116 | 6,040.03 | 6,125.31 | 6,185.72 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-27T10:18:51Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52093251963-1-71f612b76a17.json) | [JSON](echo/records/2026/52093251963-1-71f612b76a17.json) |
| 2026-12-26T09:57:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51930952342-1-71f612b76a17.json) | [JSON](echo/records/2026/51930952342-1-71f612b76a17.json) |
| 2026-12-25T10:30:06Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51770338577-1-71f612b76a17.json) | [JSON](echo/records/2026/51770338577-1-71f612b76a17.json) |
| 2026-12-24T10:20:08Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51563807833-1-71f612b76a17.json) | [JSON](echo/records/2026/51563807833-1-71f612b76a17.json) |
| 2026-12-23T09:58:40Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51303124841-1-71f612b76a17.json) | [JSON](echo/records/2026/51303124841-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
