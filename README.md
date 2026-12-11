# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-11T19:32:08Z](https://github.com/farbenbuilds/zslay/actions/runs/48858596934) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](./contracts/0654a1fc00a723f950b001981660993485abcd727d18efdc85e39cb68604ccbc.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,377,907 |
| `header_decode_masked` | 8 | 6.33 | 157,892,078 |
| `payload_mask_1024b` | 1,024 | 19.63 | 50,944,381 |
| `conn_rx_state_128b` | 136 | 20.16 | 49,599,115 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-11T19:32:08Z](https://github.com/farbenbuilds/zslay/actions/runs/48858596934) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 13,145 | 71.59 | 90.45 | 101.77 |
| 1 | 1,024 | 7,711 | 118.22 | 148.11 | 161.96 |
| 64 | 128 | 23,335 | 2,701.20 | 2,753.66 | 2,804.75 |
| 64 | 1,024 | 10,618 | 5,885.08 | 5,970.14 | 6,023.95 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-11T19:32:08Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48858596934-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48858596934-1-5a3dd8e713d6.json) |
| 2026-12-10T18:08:03Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48611859920-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48611859920-1-5a3dd8e713d6.json) |
| 2026-12-09T16:41:14Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48351324210-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48351324210-1-5a3dd8e713d6.json) |
| 2026-12-08T14:24:24Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48080362990-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48080362990-1-5a3dd8e713d6.json) |
| 2026-12-07T13:21:23Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47829026367-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47829026367-1-5a3dd8e713d6.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
