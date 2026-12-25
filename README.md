# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-25T10:30:06Z](https://github.com/farbenbuilds/zslay/actions/runs/51770338577) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.54 | 648,167,953 |
| `header_decode_masked` | 8 | 7.29 | 137,217,503 |
| `payload_mask_1024b` | 1,024 | 34.22 | 29,225,828 |
| `conn_rx_state_128b` | 136 | 20.48 | 48,831,868 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-25T10:30:06Z](https://github.com/farbenbuilds/zslay/actions/runs/51770338577) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,886 | 77.61 | 104.98 | 116.33 |
| 1 | 1,024 | 7,663 | 126.00 | 154.19 | 168.44 |
| 64 | 128 | 21,261 | 3,047.14 | 3,129.17 | 3,198.44 |
| 64 | 1,024 | 9,522 | 6,290.13 | 6,426.04 | 7,002.79 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-25T10:30:06Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51770338577-1-71f612b76a17.json) | [JSON](echo/records/2026/51770338577-1-71f612b76a17.json) |
| 2026-12-24T10:20:08Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51563807833-1-71f612b76a17.json) | [JSON](echo/records/2026/51563807833-1-71f612b76a17.json) |
| 2026-12-23T09:58:40Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51303124841-1-71f612b76a17.json) | [JSON](echo/records/2026/51303124841-1-71f612b76a17.json) |
| 2026-12-22T10:11:54Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51030168582-1-71f612b76a17.json) | [JSON](echo/records/2026/51030168582-1-71f612b76a17.json) |
| 2026-12-21T10:32:21Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50780643108-1-71f612b76a17.json) | [JSON](echo/records/2026/50780643108-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
