# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-12-06T11:54:43Z](https://github.com/farbenbuilds/zslay/actions/runs/47645975385) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](./contracts/0654a1fc00a723f950b001981660993485abcd727d18efdc85e39cb68604ccbc.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 1.05 | 953,961,803 |
| `header_decode_masked` | 8 | 9.10 | 109,907,864 |
| `payload_mask_1024b` | 1,024 | 23.17 | 43,162,313 |
| `conn_rx_state_128b` | 136 | 25.49 | 39,227,993 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-12-06T11:54:43Z](https://github.com/farbenbuilds/zslay/actions/runs/47645975385) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 9,215 | 95.39 | 147.82 | 164.65 |
| 1 | 1,024 | 6,211 | 149.22 | 200.84 | 216.88 |
| 64 | 128 | 16,518 | 3,887.93 | 4,003.21 | 4,877.81 |
| 64 | 1,024 | 7,708 | 7,847.11 | 10,862.94 | 10,904.16 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-12-06T11:54:43Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47645975385-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47645975385-1-5a3dd8e713d6.json) |
| 2026-12-05T11:56:54Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47516757595-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47516757595-1-5a3dd8e713d6.json) |
| 2026-12-04T04:16:18Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47264893279-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47264893279-1-5a3dd8e713d6.json) |
| 2026-12-03T02:14:15Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/47017576167-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/47017576167-1-5a3dd8e713d6.json) |
| 2026-12-01T21:02:57Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/46743802369-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/46743802369-1-5a3dd8e713d6.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
