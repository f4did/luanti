# AFCRAFT

Standalone, offline-first voxel sandbox for Windows and Android.

**Status (2026-12-29): version 0.4 packaged on Luanti 5.18.1. The owner reports 0.1 works on their devices; 0.2 to 0.4 have been tested on Linux only.**

| Document | Contents |
|---|---|
| docs/ARCHITECTURE_REPORT.md | Repository research, measurements, engine comparison |
| docs/ENGINE_ARCHITECTURE.md | Technical specification |
| docs/DECISIONS.md | Architecture decision records |
| docs/LICENSE_INVENTORY.md | Licences and obligations |
| docs/PERFORMANCE_AND_TESTING.md | Targets, budgets, test plan |
| docs/BUILD_SETUP.md | Windows and Android setup |
| docs/ROADMAP.md | Milestones and status |
| patches/ | One experimental engine patch (not for release as is) |
| tools/determinism_probe.sh | Same-seed terrain comparison |
| docs/CHANGELOG.md | What changed in each build |
| menu/ | AFCRAFT start screen (replaces builtin/mainmenu; LGPL-2.1-or-later) |
| tools/make_art.py, tools/mkapk.py | Generate art; inject menu and game into the official APK |

tools/menu_source.png is a darkened screenshot of an AFCRAFT world; tools/make_ui_art.py (run after
the other art scripts) turns it and the logo into the menu and interface art.
