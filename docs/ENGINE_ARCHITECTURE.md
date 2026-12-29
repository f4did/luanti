# Engine architecture (specification; nothing here is AFCRAFT-implemented yet)

**Layout.** Keep Luanti's tree. Add `games/afcraft/mods/` (our content), `tools/`, `docs/`. Keep engine changes small, one concern per commit, so upstream merges stay possible.

**Game modules.** `af_core` (registries, rules), `af_blocks`, `af_items`, `af_craft`, `af_mapgen`, `af_survival`, `af_creative`, `af_world` (dimensions, time, weather), `af_ui`. Ids are `afcraft:`-style through mod names fixed before release, for example mod `afcraft` registering `afcraft:stone`.

**Rendering.** Start with the existing renderer (GLES2 on Android, OpenGL on Windows). Profile before changing. Candidates in order: vertex data size, merging flat faces, draw-call batching, shadow quality tiers.

**World generation.** Start with mapgen v7 and engine biomes. Rules: every random choice is seeded from world seed + position; store `generator_version` in world metadata; a same-seed test runs in CI; no generation logic that depends on chunk order.

**Chunks.** Keep 16³ blocks (the requirement's 16×16 footprint with vertical size 16). Change only if a benchmark justifies it.

**Storage.** SQLite as today. `.afworld` version 1: a zip with `manifest.json` (format version, engine version, generator version, seed, mods and versions, SHA-256 of each file), consistent database copies made with SQLite's backup API, and world settings. Import: unpack to a temporary folder; reject absolute paths, `..`, links and oversize entries; verify hashes; never run world-bundled scripts without consent; never overwrite, always create a new world folder; rename into place last. Backups use the same writer with rotation.

**Multiplayer.** Server authoritative for blocks and inventory. Add movement validation and transport encryption before public servers. Roles map onto Luanti privileges plus area protection.

**Platform.** SDL2 layer as upstream. Android first-run unpack and file access as upstream. World format identical on both.

**Modding.** Luanti's Lua API and sandbox, plus a documented `afcraft` API with a version number. Unknown node names are preserved by the engine; test this for items and entities too.

**UI.** New main menu and inventory using existing formspecs first; touch layout defaults of our own.
