# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-10T18:08:03Z](https://github.com/farbenbuilds/zslay/actions/runs/48611859920) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](./contracts/0654a1fc00a723f950b001981660993485abcd727d18efdc85e39cb68604ccbc.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.92 | 1,086,413,315 |
| `header_decode_masked` | 8 | 6.40 | 156,245,361 |
| `payload_mask_1024b` | 1,024 | 19.64 | 50,911,546 |
| `conn_rx_state_128b` | 136 | 20.14 | 49,650,091 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-10T18:08:03Z](https://github.com/farbenbuilds/zslay/actions/runs/48611859920) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 12,844 | 72.08 | 96.00 | 108.16 |
| 1 | 1,024 | 7,643 | 122.67 | 161.54 | 248.48 |
| 64 | 128 | 23,305 | 2,668.34 | 3,363.93 | 3,378.36 |
| 64 | 1,024 | 10,272 | 5,887.92 | 7,634.80 | 7,705.94 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-10T18:08:03Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48611859920-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48611859920-1-5a3dd8e713d6.json) |
| 2026-12-09T16:41:14Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48351324210-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48351324210-1-5a3dd8e713d6.json) |
| 2026-12-08T14:24:24Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/48080362990-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/48080362990-1-5a3dd8e713d6.json) |
| 2026-12-07T13:21:23Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47829026367-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47829026367-1-5a3dd8e713d6.json) |
| 2026-12-06T11:54:43Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47645975385-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47645975385-1-5a3dd8e713d6.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
