# AFCRAFT technical architecture report (Phase 0)

Inspected 2026-12-29. Evidence tags: **[S]** source read, **[D]** documentation or web page only, **[M]** measured here.

## Summary
- **Recommendation:** fork Luanti, write an original AFCRAFT game on top, change the engine where requirements demand it.
- **Blocker 1, world size:** block positions are 16-bit. The world stops at ±31,007 nodes. [S]
- **Blocker 2, determinism:** same seed, version and settings produced different terrain between runs. [M] One cause is found and partly fixed.
- **Other gaps:** no dimension system, no world export/import, no transport encryption, movement decided by the client. [S]
- **Not verified:** Windows build, Android build, any run of the graphical client, any device performance.

## 1. Versions inspected
| Repository | Branch | Commit | Commit date | Activity |
|---|---|---|---|---|
| luanti-org/luanti | master | 81b84b8e8a5e17c09e56dbb14dd3090b2a87f2ba | 2026-12-27 | 1,680 commits since 2025-01-01 |
| VoxeLibre/VoxeLibre | master | 4492ce6ff8d856daa4567abe2ea689f4e7a39842 | 2026-09-15 | 1,558 commits since 2025-01-01 (GitHub copy; may lag upstream) |
| fstltna/multicraft | main | 2dfaacb71f242369071fcb07376b32b15bbb00d8 | 2023-08-27 | 5 commits in total |
| Unarelith/OpenMiner | master | 19a63c4691bb0bc235f60508861a72119094c72d | 2023-11-20 | No commit since |
| mineclonia/mineclonia (Codeberg, official) | main | b3eea695b3 (short) | 2026-12-27 | 19,033 commits [D] |

**Mineclonia limitation:** this workspace could not clone Codeberg. Its entries below come from web pages, so **no Mineclonia source was inspected**.

## 2. Repository reports

### 2.1 Luanti
1–3. See table. Very active.
4. Build: CMake (C++17, version 5.19.0 development); Android through Gradle + NDK.
5. Languages: C++, Lua, Java.
6. Core: client and server in C++; single-player runs a local server; games and mods are Lua. [S]
7. Rendering: bundled IrrlichtMt fork with OpenGL, OpenGL 3 and GLES2 drivers, SDL2 windowing. Per-block mesh generation, meshes grouped by `client_mesh_chunk`, occlusion culling, optional shadows. No greedy meshing and no Vulkan found. [S]
8. World generation: C++ generators (v5, v6, v7, valleys, carpathian, fractal, flat, singlenode) with biomes, ores, decorations, schematics; up to 4 emerge threads by default, limited by RAM. [S]
9. Storage: 16³ MapBlocks, node = 16-bit content id + two parameter bytes, zstd, name-to-id table per block. SQLite default (also LevelDB, Redis, PostgreSQL). New databases key blocks by separate x, y, z columns. No generator-version field found. [S]
10. Networking: own protocol over UDP with reliable and unreliable sending on 3 channels, protocol version 55, SRP password authentication. No transport encryption found. [S]
11. Android: SDL activity, touch controls with a layout editor, asset unpack service, and a DocumentsProvider exposing the data folder to file managers. minSdk 21, compile/target SDK 36, NDK 30.0.16248370, four ABIs. [S]
12. Modding: mature Lua API with a whitelist sandbox for server mods. [S]
13. Performance: mesh worker queue that merges repeat updates and prioritises urgent ones; reference-counted neighbour data; profiler scopes; lower Android defaults (view range 80, 2,200 client blocks, simple leaves, no post-processing). [S]
14. Licence: LGPL-2.1-or-later (code); media mostly CC BY-SA; see inventory.
15. Learn from: the mesh queue, stable string names with preserved unknown nodes, database abstraction, one codebase for both platforms.
16. Weaknesses: the two blockers above; client-side movement (`process_PlayerPos` accepts the client's position, then runs a speed check that is skipped in single-player); formspec UI, which the project's own direction document wants replaced. [S/D]
17. Do not adopt: its branding and base textures, the public server list, the current main menu.

### 2.2 MultiCraft (fstltna copy)
1–3. See table. Looks like a one-time snapshot of MultiCraft2, with build output committed (`CMakeCache.txt`, `CMakeFiles`, `bin/multicraft`, `debug.txt`). [S]
4. CMake for desktop; Gradle + `Android.mk` (ndk-build) for Android. 5. C++, Lua, Kotlin, Java.
6–9. A Minetest fork with the same client/server, mapgen, database and mesh layout, but older: protocol 39, map format 28 (Luanti: 55 and 29). [S]
10. Minetest UDP protocol. [S]
11. Kotlin `MainActivity`, `GameActivity` extending `SDLActivity`, asset unzip worker, storage under the app's external files folder, three ABIs, SDK 33, NDK 25.2, prebuilt native dependencies downloaded from a release. `src/gui/touchscreengui.cpp` implements joystick and buttons. [S]
12. Minetest Lua API. 13. Nothing found that current Luanti lacks (not diffed file by file).
14. **Conflict confirmed:** README badge says LGPL-3.0+, `LICENSE` is GPL-3.0 text, 551 source headers say LGPL version 3.0. [S]
15. Learn from: unpacking assets on first run; per-ABI APKs.
16–17. Do not adopt: the code base (stale), its Android build files, its branding, or `UnzipWorker.kt`'s extraction, which writes `entry.name` without a path check. That is tolerable for bundled assets and unsafe for imported worlds. [S]

### 2.3 OpenMiner
1–3. See table. Dormant.
4. CMake with git submodules. 5. C++17, Lua.
6. Separate `source/common`, `client`, `server`; EnTT entities; sol2 bindings. [S]
7. bgfx; chunk meshes built by a thread pool from a copy of the chunk. 8. Server-side terrain generator with biomes and trees; README lists seed-based worldgen as missing. [S/D]
9. One flat file per world, rewritten with truncation (not atomic); blocks stored by **numeric** id, and a source comment notes the registry is not saved. Chunks are 16×16×32. [S]
10. SFML TCP only. [S] 11. No Android project found.
12. Lua registration of blocks, items, recipes, biomes, entities, dimensions, mod loading. [S/D]
13. Threaded meshing. 14. LGPL-2.1-or-later (headers).
15. Learn from: the common/client/server split, dimension registration as a first-class API.
16. Missing per README: fluids, caves tunnels, particles, clouds, seeds. [D]
17. Do not adopt: the save format, TCP transport, numeric ids on disk.

### 2.4 VoxeLibre
1–3. See table. Active.
4. No build step; it is a Luanti game. 5. Lua (523 files, about 140,000 lines). [M]
6. Mod packs: CORE, ITEMS (largest), ENTITIES, ENVIRONMENT, MAPGEN, HUD, HELP, PLAYER, MISC. [S]
7. Uses Luanti's renderer. 8. Engine decorations plus Lua generators registered through `mcl_mapgen_core`; villages, dungeons, strongholds, mineshafts. 9. Luanti storage. 10. Luanti networking. 11. Luanti app.
12. Internal APIs per mod. 13. Lua pathfinding on top of `minetest.find_path`; CI with server start-up tests. [S]
14. GPL-3.0-or-later code; mixed media, much derived from the Pixel Perfection pack. [S]
15. Learn from: splitting content into small mods, group-based properties, a unit-test mod and headless start-up tests in CI.
16. Weaknesses: large interdependent Lua; dimensions are Y-height bands in one map (`mcl_worlds.y_to_layer`). [S]
17. Do not adopt: any code or media (GPL, and deliberately Minecraft-like).

### 2.5 Mineclonia (web pages only)
1–3. See table. Release 0.124.1 (2026-10-22) seen on the releases page. [D]
4–5. Luanti game, about 95.6% Lua; requires Luanti 5.10+. 6–7, 9–11. Same engine basis as VoxeLibre.
8. A new asynchronous, parallel Lua level generator was merged 2025-10-16 (pull request 3419). Its author recommended several mapgen threads and a recent x86 CPU; a maintainer found it slow and wanted it usable on Android. [D]
12–13. Stated focus on stability and multiplayer performance, reworked mob pathfinding and AI. [D]
14. GPL-3.0-or-later code, CC BY-SA 4.0 media. [D]
15. Learn from: performance on weak devices has to gate new world-generation features.
16–17. Do not adopt any code. In pull request 3419 a contributor alleged parts were written by comparing with decompiled Minecraft code; the author disputed it. The part of the thread read showed no final decision. Treat it as a provenance risk. [D]

## 3. Technical validation

Environment: Linux x86-64 cloud VM, 2 cores (Xeon 2.3 GHz), 7.8 GB RAM, GCC 13.3, LuaJIT, Release build, LTO off.

| Check | Result [M] |
|---|---|
| Build client, server, tests, benchmarks | Succeeded, 454 s |
| Unit tests | 330 run, 0 failed |
| Benchmarks | Ran; no baseline to compare against yet |
| VoxeLibre headless, generate 2.87 million nodes | 2.66–2.69 s (1 thread), 1.61–2.03 s (4 threads) |
| Peak server memory in that run | ~455 MB (1 thread), ~565 MB (4 threads) |

These are server-only figures on a desktop-class VM. They say nothing about phone frame rates. They do suggest a game as large as VoxeLibre will be tight on entry-level phones, where the server and client share one process.

### Determinism
Same seed (12345), region of 2,867,200 nodes, two fresh worlds per row. One pair each, so counts will vary.

| Setup | Nodes that differ |
|---|---|
| VoxeLibre, 1 thread | 13,882 |
| VoxeLibre, 4 threads | 14,074 |
| VoxeLibre, engine decorations off, 1 thread | 0 |
| Minimal test game (decoration + ore, no schematics), 1 thread | 0 |
| Minimal test game, 4 threads | 167 |
| **Patched engine**, VoxeLibre, 1 thread | **149** |
| **Patched engine**, VoxeLibre, 4 threads | **4,768** |
| Control: different seed (test game) | 600,838 |

- **Cause 1 [S]:** `mg_schematic.cpp` chooses schematic nodes, slices and rotation with the global `myrand_range`. The patch seeds it by position. Unit tests still pass (330/0).
- **Cause 2 [M, mechanism inferred]:** multi-threaded generation gives order-dependent results, probably where neighbouring chunks write into each other. Not fixed.
- **Residual 149:** unexplained.
- The patch is a spike. It ignores the world seed (tree shapes repeat across worlds at equal positions) and also changes schematic placement from Lua.

## 4. Engine comparison
| Criterion | A. Fork Luanti | B. Reuse selected subsystems | C. New engine |
|---|---|---|---|
| Time to a playable Android + PC build | Shortest: both targets exist upstream | Long: parts are tightly coupled | Longest |
| World size requirement | Fails today; costly retrofit | Depends on parts taken | Designed in from the start |
| Determinism | Fails today; fixable in places (shown above) | Same if mapgen is reused | Designed in |
| Rendering freedom | Limited by IrrlichtMt, changeable over time | High | Full |
| Memory control | Proven limits, not tuned for our targets | Mixed | Full, after much work |
| Multiplayer and modding | Working now | Must be re-integrated | Build from zero |
| Saves | SQLite, stable names, unknown nodes preserved | Reusable | Build from zero |
| Maintenance | Merge cost grows with each engine change | Worst: diverged copies | All ours |
| Licence | LGPL-2.1+ for engine changes | Same for copied parts | Free choice |

**Why not B:** map, mapblock, node definitions, protocol and mesh code share types (2,434 lines in 189 files mention `v3s16`), so lifting parts out keeps the limits without keeping upstream fixes.

**Why not C:** it solves both blockers but delays a playable game until rendering, streaming, saving, networking, Android and modding all exist.

**Choose A, with a gate.** Before the world format is frozen, a time-boxed spike widens positions to 32-bit (ADR-003). If it fails, revisit C while little is invested.

## Sources
- Source trees at the commits above
- https://codeberg.org/mineclonia/mineclonia/ , /releases , /pulls/3419
