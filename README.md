# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-30T10:44:42Z](https://github.com/farbenbuilds/zslay/actions/runs/52733010962) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,389,710 |
| `header_decode_masked` | 8 | 6.34 | 157,686,176 |
| `payload_mask_1024b` | 1,024 | 25.07 | 39,882,093 |
| `conn_rx_state_128b` | 136 | 20.82 | 48,028,387 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-30T10:44:42Z](https://github.com/farbenbuilds/zslay/actions/runs/52733010962) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,753 | 74.93 | 98.20 | 110.03 |
| 1 | 1,024 | 7,775 | 124.88 | 154.20 | 162.48 |
| 64 | 128 | 23,794 | 2,674.90 | 2,757.22 | 4,120.00 |
| 64 | 1,024 | 10,536 | 5,823.36 | 6,787.71 | 7,670.71 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-30T10:44:42Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52733010962-1-71f612b76a17.json) | [JSON](echo/records/2026/52733010962-1-71f612b76a17.json) |
| 2026-12-29T10:57:37Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52505309246-1-71f612b76a17.json) | [JSON](echo/records/2026/52505309246-1-71f612b76a17.json) |
| 2026-12-28T11:27:55Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52284813937-1-71f612b76a17.json) | [JSON](echo/records/2026/52284813937-1-71f612b76a17.json) |
| 2026-12-27T10:18:51Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52093251963-1-71f612b76a17.json) | [JSON](echo/records/2026/52093251963-1-71f612b76a17.json) |
| 2026-12-26T09:57:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51930952342-1-71f612b76a17.json) | [JSON](echo/records/2026/51930952342-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
