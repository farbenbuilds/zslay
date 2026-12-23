# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-23T09:58:40Z](https://github.com/farbenbuilds/zslay/actions/runs/51303124841) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,413,315 |
| `header_decode_masked` | 8 | 6.30 | 158,734,442 |
| `payload_mask_1024b` | 1,024 | 19.65 | 50,898,589 |
| `conn_rx_state_128b` | 136 | 20.78 | 48,116,735 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-23T09:58:41Z](https://github.com/farbenbuilds/zslay/actions/runs/51303124841) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,767 | 71.83 | 93.69 | 107.20 |
| 1 | 1,024 | 7,803 | 135.19 | 157.22 | 169.74 |
| 64 | 128 | 23,427 | 2,649.98 | 2,745.32 | 3,326.56 |
| 64 | 1,024 | 10,503 | 5,832.59 | 5,926.14 | 6,214.49 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-23T09:58:40Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51303124841-1-71f612b76a17.json) | [JSON](echo/records/2026/51303124841-1-71f612b76a17.json) |
| 2026-12-22T10:11:54Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51030168582-1-71f612b76a17.json) | [JSON](echo/records/2026/51030168582-1-71f612b76a17.json) |
| 2026-12-21T10:32:21Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50780643108-1-71f612b76a17.json) | [JSON](echo/records/2026/50780643108-1-71f612b76a17.json) |
| 2026-12-20T09:23:22Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50606712381-1-71f612b76a17.json) | [JSON](echo/records/2026/50606712381-1-71f612b76a17.json) |
| 2026-12-19T09:12:05Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50469050750-1-71f612b76a17.json) | [JSON](echo/records/2026/50469050750-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
