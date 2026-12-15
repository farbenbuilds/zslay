# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-15T23:03:04Z](https://github.com/farbenbuilds/zslay/actions/runs/49669133148) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](./contracts/0348f44139d26331d044e853cf7b5d09636000aa2f3ac8d660ce2f27f1374b9b.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.13 | 882,612,533 |
| `header_decode_masked` | 8 | 5.60 | 178,668,739 |
| `payload_mask_1024b` | 1,024 | 18.80 | 53,201,960 |
| `conn_rx_state_128b` | 136 | 13.99 | 71,469,054 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-15T23:03:04Z](https://github.com/farbenbuilds/zslay/actions/runs/49669133148) from [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 13,842 | 72.90 | 85.56 | 97.81 |
| 1 | 1,024 | 9,705 | 106.75 | 127.83 | 139.03 |
| 64 | 128 | 27,342 | 2,288.00 | 2,626.50 | 2,696.25 |
| 64 | 1,024 | 13,218 | 4,538.85 | 5,344.03 | 5,544.41 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-15T23:03:04Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49669133148-1-71f612b76a17.json) | [JSON](echo/records/2026/49669133148-1-71f612b76a17.json) |
| 2026-12-14T19:11:11Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49368679806-1-71f612b76a17.json) | [JSON](echo/records/2026/49368679806-1-71f612b76a17.json) |
| 2026-12-13T17:38:35Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49141354392-1-71f612b76a17.json) | [JSON](echo/records/2026/49141354392-1-71f612b76a17.json) |
| 2026-12-12T18:10:34Z | [`71f612b76a17`](https://github.com/farbenbuilds/zslay/commit/71f612b76a1755c9621a01d2fa290b4263650326) | [JSON](records/2026/49007843635-1-71f612b76a17.json) | [JSON](echo/records/2026/49007843635-1-71f612b76a17.json) |
| 2026-12-11T19:32:08Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48858596934-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48858596934-1-5a3dd8e713d6.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
