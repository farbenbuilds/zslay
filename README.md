# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-05T11:56:54Z](https://github.com/farbenbuilds/zslay/actions/runs/47516757595) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](./contracts/0654a1fc00a723f950b001981660993485abcd727d18efdc85e39cb68604ccbc.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.96 | 1,042,405,037 |
| `header_decode_masked` | 8 | 6.58 | 151,934,814 |
| `payload_mask_1024b` | 1,024 | 20.24 | 49,414,317 |
| `conn_rx_state_128b` | 136 | 21.07 | 47,458,164 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-05T11:56:55Z](https://github.com/farbenbuilds/zslay/actions/runs/47516757595) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 11,925 | 77.33 | 113.65 | 130.14 |
| 1 | 1,024 | 7,564 | 128.33 | 157.07 | 174.05 |
| 64 | 128 | 21,103 | 3,061.86 | 3,204.66 | 4,246.81 |
| 64 | 1,024 | 9,671 | 6,529.78 | 6,844.16 | 8,042.18 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-05T11:56:54Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47516757595-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47516757595-1-5a3dd8e713d6.json) |
| 2026-12-04T04:16:18Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47264893279-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47264893279-1-5a3dd8e713d6.json) |
| 2026-12-03T02:14:15Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47017576167-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47017576167-1-5a3dd8e713d6.json) |
| 2026-12-01T21:02:57Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/46743802369-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/46743802369-1-5a3dd8e713d6.json) |
| 2026-11-30T13:37:27Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/46429741397-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/46429741397-1-5a3dd8e713d6.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
