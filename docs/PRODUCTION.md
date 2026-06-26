# Production & Scale Notes

## Current Build Status

The Suspicious codebase includes:

- **Full gameplay systems** (server-authoritative): roles, missions, accusations, meetings, events, security, progression, monetization
- **12 districts** built procedurally via `MapBuilder` with styled props, roads, and lighting
- **Professional UI** with themed HUD, cosmetic shop, accusation panel, and meeting overlays
- **Cosmetic catalog** (30+ items) with trails, spawn effects, and shop UI

## What Still Requires Studio / Live Ops

| Item | Status |
|------|--------|
| Custom MeshParts / FBX art | Use AssetFactory placeholders; swap with uploaded meshes in Studio |
| Roblox Catalog AssetIds | Set real IDs in `CosmeticConfig.lua` after publishing UGC |
| Gamepass / DevProduct IDs | Set in `CosmeticConfig.lua` and Roblox Creator Dashboard |
| DataStore | Enable API Services in Game Settings before live publish |
| Git remote / push | Local commits only until you `git remote add origin <url>` |

## 5000 CCU Recommendations

1. **StreamingEnabled** — enabled in `BuildMap.server.lua`
2. **Private servers** — use MemoryStore for cross-server lobby if scaling beyond one place
3. **Part budget** — current map is ~2000–3500 parts; consolidate to MeshParts for production
4. **DataStore** — use ProfileService or SessionLocking for high concurrency saves
5. **Remote rate limiting** — add cooldown checks on all client→server remotes (partially implemented)
6. **NPC guards** — replace Part-based guards with single-mesh rigs + pathfinding for lower part count

## Testing Solo

Set `MinPlayers = 1` in `GameConfig.lua` temporarily, then revert before publish.
