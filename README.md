# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-31T11:04:20Z](https://github.com/farbenbuilds/zslay/actions/runs/52950989453) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.62 | 618,031,693 |
| `header_decode_masked` | 8 | 7.78 | 128,524,958 |
| `payload_mask_1024b` | 1,024 | 24.70 | 40,492,371 |
| `conn_rx_state_128b` | 136 | 18.80 | 53,199,611 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-31T11:04:20Z](https://github.com/farbenbuilds/zslay/actions/runs/52950989453) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,538 | 77.94 | 93.64 | 109.25 |
| 1 | 1,024 | 7,969 | 121.67 | 143.09 | 158.87 |
| 64 | 128 | 21,822 | 2,908.06 | 2,992.57 | 3,013.95 |
| 64 | 1,024 | 10,119 | 6,100.09 | 7,901.40 | 7,999.11 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-31T11:04:20Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52950989453-1-71f612b76a17.json) | [JSON](echo/records/2026/52950989453-1-71f612b76a17.json) |
| 2026-12-30T10:44:42Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52733010962-1-71f612b76a17.json) | [JSON](echo/records/2026/52733010962-1-71f612b76a17.json) |
| 2026-12-29T10:57:37Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52505309246-1-71f612b76a17.json) | [JSON](echo/records/2026/52505309246-1-71f612b76a17.json) |
| 2026-12-28T11:27:55Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52284813937-1-71f612b76a17.json) | [JSON](echo/records/2026/52284813937-1-71f612b76a17.json) |
| 2026-12-27T10:18:51Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52093251963-1-71f612b76a17.json) | [JSON](echo/records/2026/52093251963-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
