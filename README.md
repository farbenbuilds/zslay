# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-26T09:57:09Z](https://github.com/farbenbuilds/zslay/actions/runs/51930952342) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.55 | 644,022,824 |
| `header_decode_masked` | 8 | 7.56 | 132,341,653 |
| `payload_mask_1024b` | 1,024 | 23.74 | 42,126,353 |
| `conn_rx_state_128b` | 136 | 18.22 | 54,886,821 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-26T09:57:09Z](https://github.com/farbenbuilds/zslay/actions/runs/51930952342) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 13,124 | 70.79 | 81.04 | 96.82 |
| 1 | 1,024 | 8,425 | 117.38 | 140.20 | 154.93 |
| 64 | 128 | 23,314 | 2,714.69 | 2,786.97 | 2,855.52 |
| 64 | 1,024 | 10,186 | 6,346.36 | 7,503.52 | 7,541.49 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-26T09:57:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51930952342-1-71f612b76a17.json) | [JSON](echo/records/2026/51930952342-1-71f612b76a17.json) |
| 2026-12-25T10:30:06Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51770338577-1-71f612b76a17.json) | [JSON](echo/records/2026/51770338577-1-71f612b76a17.json) |
| 2026-12-24T10:20:08Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51563807833-1-71f612b76a17.json) | [JSON](echo/records/2026/51563807833-1-71f612b76a17.json) |
| 2026-12-23T09:58:40Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51303124841-1-71f612b76a17.json) | [JSON](echo/records/2026/51303124841-1-71f612b76a17.json) |
| 2026-12-22T10:11:54Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51030168582-1-71f612b76a17.json) | [JSON](echo/records/2026/51030168582-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
