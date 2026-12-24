# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-24T10:20:08Z](https://github.com/farbenbuilds/zslay/actions/runs/51563807833) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.25 | 800,505,920 |
| `header_decode_masked` | 8 | 6.00 | 166,759,774 |
| `payload_mask_1024b` | 1,024 | 20.31 | 49,226,480 |
| `conn_rx_state_128b` | 136 | 14.38 | 69,546,011 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-24T10:20:08Z](https://github.com/farbenbuilds/zslay/actions/runs/51563807833) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 22,712 | 32.10 | 60.51 | 72.00 |
| 1 | 1,024 | 12,871 | 67.60 | 96.87 | 112.83 |
| 64 | 128 | 38,515 | 1,655.73 | 1,693.19 | 1,721.03 |
| 64 | 1,024 | 15,756 | 3,949.68 | 4,280.38 | 4,340.30 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-24T10:20:08Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51563807833-1-71f612b76a17.json) | [JSON](echo/records/2026/51563807833-1-71f612b76a17.json) |
| 2026-12-23T09:58:40Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51303124841-1-71f612b76a17.json) | [JSON](echo/records/2026/51303124841-1-71f612b76a17.json) |
| 2026-12-22T10:11:54Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/51030168582-1-71f612b76a17.json) | [JSON](echo/records/2026/51030168582-1-71f612b76a17.json) |
| 2026-12-21T10:32:21Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50780643108-1-71f612b76a17.json) | [JSON](echo/records/2026/50780643108-1-71f612b76a17.json) |
| 2026-12-20T09:23:22Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/50606712381-1-71f612b76a17.json) | [JSON](echo/records/2026/50606712381-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
