# zslay benchmark results

Results from the scheduled and manual benchmark workflow on `main`. Each table shows the latest published run for its suite. GitHub-hosted runner hardware and load vary, so compare runs with their workload and environment metadata.

## Core framing operations

Latest: [2026-11-29T11:56:05Z](https://github.com/farbenbuilds/zslay/actions/runs/46259434217) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](./contracts/0654a1fc00a723f950b001981660993485abcd727d18efdc85e39cb68604ccbc.md)

| Case | Bytes per operation | ns/op | ops/s |
| --- | ---: | ---: | ---: |
| `header_encode_masked` | 8 | 0.67 | 1,497,207,708 |
| `header_decode_masked` | 8 | 3.87 | 258,742,923 |
| `payload_mask_1024b` | 1,024 | 14.93 | 66,995,525 |
| `conn_rx_state_128b` | 136 | 12.44 | 80,372,866 |

Core operations run in process; they do not include socket I/O.

## WebSocket echo round trips

Latest: [2026-11-29T11:56:05Z](https://github.com/farbenbuilds/zslay/actions/runs/46259434217) from [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3); [workload contract](echo/contracts/0d9d35373fdc3a4a064ed27b72538ac2b3c4c90b3bfefc3a3015991821d0326e.md)

| Connections | Payload (bytes) | round trips/s | p50 RTT (us) | p95 RTT (us) | p99 RTT (us) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 18,980 | 48.93 | 57.68 | 65.59 |
| 1 | 1,024 | 11,874 | 81.41 | 93.80 | 105.18 |
| 64 | 128 | 28,784 | 2,143.57 | 2,452.97 | 2,465.78 |
| 64 | 1,024 | 15,856 | 3,886.10 | 4,012.26 | 4,283.09 |

Each echo operation is one validated masked request and unmasked response over loopback TCP.
Core ops/s and echo round trips/s measure different work and are not directly comparable.

## Recent runs

| Recorded (UTC) | Source | Core record | Echo record |
| --- | --- | --- | --- |
| 2026-11-29T11:56:05Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/46259434217-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/46259434217-1-5a3dd8e713d6.json) |
| 2026-11-28T11:44:29Z | [`5a3dd8e713d6`](https://github.com/farbenbuilds/zslay/commit/5a3dd8e713d63dc164fb54097136c66723b9d9d3) | [JSON](records/2026/46141049003-1-5a3dd8e713d6.json) | [JSON](echo/records/2026/46141049003-1-5a3dd8e713d6.json) |
| 2026-11-27T12:16:20Z | [`cad1c759c31b`](https://github.com/farbenbuilds/zslay/commit/cad1c759c31b2fa7c80392ccfadab90a3a1ed762) | [JSON](records/2026/45996793322-1-cad1c759c31b.json) | [JSON](echo/records/2026/45996793322-1-cad1c759c31b.json) |
| 2026-11-26T12:36:33Z | [`cad1c759c31b`](https://github.com/farbenbuilds/zslay/commit/cad1c759c31b2fa7c80392ccfadab90a3a1ed762) | [JSON](records/2026/45819911204-1-cad1c759c31b.json) | [JSON](echo/records/2026/45819911204-1-cad1c759c31b.json) |
| 2026-11-25T12:52:33Z | [`cad1c759c31b`](https://github.com/farbenbuilds/zslay/commit/cad1c759c31b2fa7c80392ccfadab90a3a1ed762) | [JSON](records/2026/45617472491-1-cad1c759c31b.json) | [JSON](echo/records/2026/45617472491-1-cad1c759c31b.json) |

[Latest core JSON](latest.json) · [Latest echo JSON](echo/latest.json) · [Complete core history](index.json) · [Complete echo history](echo/index.json) · [Benchmark workflow](https://github.com/farbenbuilds/zslay/actions/workflows/benchmark.yml)
