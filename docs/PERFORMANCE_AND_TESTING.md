# Performance targets and testing

Targets are goals, not requirements for users. Test devices: an 8 GB Windows 11 laptop with integrated graphics and a mid-range Android phone.

| Tier | Proposed reference | Frame target | View range start | Memory budget (whole app) |
|---|---|---|---|---|
| Entry Android | 3 GB RAM, GLES2/3 | 30 FPS (33.3 ms) | 60–80 | 700 MB |
| Mid/high Android | 6 GB+ | 60 FPS (16.7 ms) | 100–160 | 1.2 GB |
| Windows | 4-core, integrated GPU, 8 GB | 60 FPS | 200 | 2 GB |

Report 95th and 99th percentile frame times. Proposed gate: 99th percentile under twice the frame target on a 10-minute fixed walk route. Test each phone warm as well as cold.

**Tests.** Engine unit tests on every change. Headless AFCRAFT start-up and content tests. Same-seed terrain comparison (1 and 4 threads, Linux, Windows and ARM). Save, kill the process, reload. Export on one platform, import on the other, both directions. Malformed `.afworld` files. Two-client block edit test. Manual touch checklist on a real phone.

## Same seed, same terrain (AFCRAFT game 0.4, engine 5.18.1, 2026-12-29)
Seed 4242, 480 x 80 x 480 region (8,192,000 nodes), compared node by node on one Linux machine.
- Two identical runs, 1 emerge thread: 0 differences.
- Chunks requested in reverse order: 134 differences, all flowing water.
- Whole area at once, 4 threads: 0 differences.
Land, trees, ores and structures matched. Not compared: Windows against Android, other seeds.
