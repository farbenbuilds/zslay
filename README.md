# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2027-01-02T10:21:21Z](https://github.com/farbenbuilds/zslay/actions/runs/53283620370) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,389,710 |
| `header_decode_masked` | 8 | 6.34 | 157,694,879 |
| `payload_mask_1024b` | 1,024 | 19.76 | 50,601,961 |
| `conn_rx_state_128b` | 136 | 20.36 | 49,128,027 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2027-01-02T10:21:22Z](https://github.com/farbenbuilds/zslay/actions/runs/53283620370) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,701 | 73.82 | 99.37 | 112.65 |
| 1 | 1,024 | 7,758 | 122.67 | 155.34 | 170.13 |
| 64 | 128 | 23,704 | 2,704.31 | 2,750.23 | 2,781.09 |
| 64 | 1,024 | 10,543 | 5,815.14 | 5,932.01 | 6,151.21 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2027-01-02T10:21:21Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2027/53283620370-1-71f612b76a17.json) | [JSON](echo/records/2027/53283620370-1-71f612b76a17.json) |
| 2027-01-01T11:02:49Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2027/53128902534-1-71f612b76a17.json) | [JSON](echo/records/2027/53128902534-1-71f612b76a17.json) |
| 2026-12-31T11:04:20Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52950989453-1-71f612b76a17.json) | [JSON](echo/records/2026/52950989453-1-71f612b76a17.json) |
| 2026-12-30T10:44:42Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52733010962-1-71f612b76a17.json) | [JSON](echo/records/2026/52733010962-1-71f612b76a17.json) |
| 2026-12-29T10:57:37Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/52505309246-1-71f612b76a17.json) | [JSON](echo/records/2026/52505309246-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
