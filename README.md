# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-22T10:11:54Z](https://github.com/farbenbuilds/zslay/actions/runs/51030168582) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.05 | 953,870,808 |
| `header_decode_masked` | 8 | 9.14 | 109,433,136 |
| `payload_mask_1024b` | 1,024 | 22.78 | 43,905,442 |
| `conn_rx_state_128b` | 136 | 25.52 | 39,191,173 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-22T10:11:55Z](https://github.com/farbenbuilds/zslay/actions/runs/51030168582) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 9,093 | 99.60 | 148.20 | 165.55 |
| 1 | 1,024 | 6,046 | 148.17 | 189.26 | 206.43 |
| 64 | 128 | 16,007 | 4,005.88 | 4,102.73 | 4,200.57 |
| 64 | 1,024 | 7,506 | 7,845.79 | 10,782.98 | 11,047.88 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-22T10:11:54Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51030168582-1-71f612b76a17.json) | [JSON](echo/records/2026/51030168582-1-71f612b76a17.json) |
| 2026-12-21T10:32:21Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50780643108-1-71f612b76a17.json) | [JSON](echo/records/2026/50780643108-1-71f612b76a17.json) |
| 2026-12-20T09:23:22Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50606712381-1-71f612b76a17.json) | [JSON](echo/records/2026/50606712381-1-71f612b76a17.json) |
| 2026-12-19T09:12:05Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50469050750-1-71f612b76a17.json) | [JSON](echo/records/2026/50469050750-1-71f612b76a17.json) |
| 2026-12-18T09:35:09Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50266963034-1-71f612b76a17.json) | [JSON](echo/records/2026/50266963034-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
