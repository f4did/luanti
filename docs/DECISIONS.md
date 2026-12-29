# Decisions

| ADR | Status | Decision |
|---|---|---|
| 001 | Proposed | Hard fork of Luanti |
| 002 | Proposed | Original AFCRAFT game in Lua; no VoxeLibre or Mineclonia code |
| 003 | Proposed, needs spike | 32-bit horizontal world positions |
| 004 | Proposed | Keep Luanti's UDP protocol; add security later |
| 005 | Proposed | Store every generated block for now |
| 006 | Proposed | Dimensions as height bands behind our own API |
| 007 | Proposed | Build Windows and Android in CI |

**001.** See the report, section 4. Cost accepted: we merge upstream fixes by hand more often as we diverge.

**002.** Keeps the game layer's licence our choice and the identity original.

**003.** Today ±31,007 nodes (about 62 km across). The requirement asks for practically infinite worlds. 32-bit gives about ±2.1 billion, so 64-bit is unnecessary. Known work: position types, database ranges, network fields (player position is 32-bit in thousandths of a node, so about ±2.1 million nodes), mapgen noise, Lua API, and camera/physics precision (32-bit float steps are about 0.003 node at 31,000 and 0.1 node at 1,000,000). Spike passes if a player can walk, dig, build, save and reload at ±1,000,000 nodes without jitter, unit tests pass, and memory rises under 10%. Do it before any released world exists. Fallback: ship bounded worlds, or reopen ADR-001.

**004.** It works on LAN, hotspot and internet today. Gaps: no encryption; movement is client-decided. Both must be addressed before public internet play. Bluetooth: phones can carry IP over Bluetooth tethering, which should work with no code (untested); a native Bluetooth transport is deferred.

**005.** Determinism is not proven, so regenerating untouched terrain could change explored land. Costs disk space. Revisit once the determinism test passes across platforms.

**006.** Luanti has no dimension system. Game code must never assume the height-band layout.

**007.** Avoids needing a powerful PC or a local Android toolchain.

## ADR-003 note (2026-12-29)
Size of the 32-bit change in 5.18.1: `v3s16` appears on 2,331 lines in 184 files of src/, plus
778 lines naming `s16`. It also changes the network protocol and the world database keys.
Current limit: 31,007 nodes each way. Not started.
