# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2027-01-01T11:02:49Z](https://github.com/farbenbuilds/zslay/actions/runs/53128902534) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,377,907 |
| `header_decode_masked` | 8 | 6.33 | 158,096,518 |
| `payload_mask_1024b` | 1,024 | 19.75 | 50,646,503 |
| `conn_rx_state_128b` | 136 | 20.16 | 49,604,823 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2027-01-01T11:02:49Z](https://github.com/farbenbuilds/zslay/actions/runs/53128902534) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,689 | 72.10 | 92.18 | 104.68 |
| 1 | 1,024 | 7,801 | 119.77 | 149.75 | 165.56 |
| 64 | 128 | 23,269 | 2,674.52 | 2,718.13 | 2,781.18 |
| 64 | 1,024 | 10,537 | 5,788.23 | 5,917.92 | 7,007.58 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2027-01-01T11:02:49Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2027/53128902534-1-71f612b76a17.json) | [JSON](echo/records/2027/53128902534-1-71f612b76a17.json) |
| 2026-12-31T11:04:20Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52950989453-1-71f612b76a17.json) | [JSON](echo/records/2026/52950989453-1-71f612b76a17.json) |
| 2026-12-30T10:44:42Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52733010962-1-71f612b76a17.json) | [JSON](echo/records/2026/52733010962-1-71f612b76a17.json) |
| 2026-12-29T10:57:37Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52505309246-1-71f612b76a17.json) | [JSON](echo/records/2026/52505309246-1-71f612b76a17.json) |
| 2026-12-28T11:27:55Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52284813937-1-71f612b76a17.json) | [JSON](echo/records/2026/52284813937-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
