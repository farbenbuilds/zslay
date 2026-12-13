# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-13T17:38:35Z](https://github.com/farbenbuilds/zslay/actions/runs/49141354392) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,413,315 |
| `header_decode_masked` | 8 | 6.33 | 157,947,940 |
| `payload_mask_1024b` | 1,024 | 19.65 | 50,879,244 |
| `conn_rx_state_128b` | 136 | 20.16 | 49,590,039 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-13T17:38:35Z](https://github.com/farbenbuilds/zslay/actions/runs/49141354392) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,657 | 74.16 | 96.95 | 110.27 |
| 1 | 1,024 | 7,815 | 121.57 | 150.54 | 165.62 |
| 64 | 128 | 22,938 | 2,715.31 | 3,381.03 | 4,399.60 |
| 64 | 1,024 | 10,755 | 5,868.48 | 5,932.94 | 5,968.04 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-13T17:38:35Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49141354392-1-71f612b76a17.json) | [JSON](echo/records/2026/49141354392-1-71f612b76a17.json) |
| 2026-12-12T18:10:34Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49007843635-1-71f612b76a17.json) | [JSON](echo/records/2026/49007843635-1-71f612b76a17.json) |
| 2026-12-11T19:32:08Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48858596934-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48858596934-1-5a3dd8e713d6.json) |
| 2026-12-10T18:08:03Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48611859920-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48611859920-1-5a3dd8e713d6.json) |
| 2026-12-09T16:41:14Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48351324210-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48351324210-1-5a3dd8e713d6.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
