# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-28T11:27:55Z](https://github.com/farbenbuilds/zslay/actions/runs/52284813937) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.05 | 953,861,709 |
| `header_decode_masked` | 8 | 9.08 | 110,133,735 |
| `payload_mask_1024b` | 1,024 | 21.78 | 45,907,043 |
| `conn_rx_state_128b` | 136 | 25.67 | 38,956,663 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-28T11:27:55Z](https://github.com/farbenbuilds/zslay/actions/runs/52284813937) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 8,511 | 99.55 | 151.26 | 169.29 |
| 1 | 1,024 | 5,859 | 162.06 | 213.81 | 237.09 |
| 64 | 128 | 15,371 | 4,122.70 | 4,260.19 | 4,360.02 |
| 64 | 1,024 | 7,316 | 8,024.82 | 8,494.39 | 10,424.85 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-28T11:27:55Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52284813937-1-71f612b76a17.json) | [JSON](echo/records/2026/52284813937-1-71f612b76a17.json) |
| 2026-12-27T10:18:51Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52093251963-1-71f612b76a17.json) | [JSON](echo/records/2026/52093251963-1-71f612b76a17.json) |
| 2026-12-26T09:57:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51930952342-1-71f612b76a17.json) | [JSON](echo/records/2026/51930952342-1-71f612b76a17.json) |
| 2026-12-25T10:30:06Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51770338577-1-71f612b76a17.json) | [JSON](echo/records/2026/51770338577-1-71f612b76a17.json) |
| 2026-12-24T10:20:08Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51563807833-1-71f612b76a17.json) | [JSON](echo/records/2026/51563807833-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
