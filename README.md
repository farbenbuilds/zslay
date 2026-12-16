# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-16T14:22:24Z](https://github.com/farbenbuilds/zslay/actions/runs/49817983520) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.91 | 1,093,517,628 |
| `header_decode_masked` | 8 | 6.29 | 158,864,058 |
| `payload_mask_1024b` | 1,024 | 19.70 | 50,756,243 |
| `conn_rx_state_128b` | 136 | 20.16 | 49,613,289 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-16T14:22:25Z](https://github.com/farbenbuilds/zslay/actions/runs/49817983520) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,465 | 74.14 | 98.24 | 111.76 |
| 1 | 1,024 | 7,770 | 121.56 | 147.71 | 161.49 |
| 64 | 128 | 23,374 | 2,697.45 | 2,782.47 | 3,490.90 |
| 64 | 1,024 | 10,097 | 6,042.36 | 7,863.48 | 7,895.16 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-16T14:22:24Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49817983520-1-71f612b76a17.json) | [JSON](echo/records/2026/49817983520-1-71f612b76a17.json) |
| 2026-12-15T23:03:04Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49669133148-1-71f612b76a17.json) | [JSON](echo/records/2026/49669133148-1-71f612b76a17.json) |
| 2026-12-14T19:11:11Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49368679806-1-71f612b76a17.json) | [JSON](echo/records/2026/49368679806-1-71f612b76a17.json) |
| 2026-12-13T17:38:35Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49141354392-1-71f612b76a17.json) | [JSON](echo/records/2026/49141354392-1-71f612b76a17.json) |
| 2026-12-12T18:10:34Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49007843635-1-71f612b76a17.json) | [JSON](echo/records/2026/49007843635-1-71f612b76a17.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
