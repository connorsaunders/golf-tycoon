# Project notes for Claude

Read `HANDOFF.md` first. This is a Roblox game two friends are building together with Team Create.

## GitHub is the source of truth for scripts
Both friends' Claude sessions push to https://github.com/connorsaunders/golf-tycoon (branch `main`).
- Before reading or changing anything: `git pull --rebase`. Never work from a stale copy or from memory of a file.
- Make one small change, commit it with a clear message, and push right away so the other person gets it.
- If the push is rejected, `git pull --rebase` and push again. If the rebase has conflicts, stop and tell the user which file and lines clash; don't guess.
- Never force-push, rewrite history, or delete branches.
- `build/09-play-golf.lua` is the file both people change most. Say in chat when you're about to edit it.
- After pulling, tell the user if the other person changed something since last time (`git log` since the last commit you made).

## How we work
- Both friends' Claudes may be connected to the same Team Create place at once. Before changing a script in Studio, read its current Source from Studio (the other person may have just changed it); never write a whole script back from memory or from an old copy.
- Don't rerun `09-play-golf.lua` from the Command Bar or rebuild the golf scripts from the repo unless Studio's GolfPlayServer/GolfPlayClient match the repo, or it will wipe the other person's Studio-only changes. Get changes into the repo first.
- Playtests are per person and don't affect the other. Edits during Play are lost on Stop.
- Claude can reach Studio directly through the Roblox Studio MCP server (Assistant → … → Manage MCP Servers). Edit with the game stopped (Play-mode edits are lost), test with a playtest, and mirror any script change into this repo so the other person gets it.
- The users are new to Roblox Studio. Give click-by-click steps and full code to paste.
- Most building is done by pasting Luau into Studio's Command Bar while the game is stopped. Say where every script goes.
- Nothing here can be run in Studio by Claude, so say what is untested. Ask for red Output text when something fails.
- The Studio place is the source of truth for hand edits. This repo holds only scripts.
- One person runs build scripts at a time. `03-course-hills.lua` clears ALL terrain.
- Edit `tools/templates/` and regenerate for 03 and 06 instead of hand-editing the generated files.

## Rules
- Use a fictional course name in the game. The layout comes from a real course that appears to be operating; never show its name on a trashed course.
- The "world class" look may be inspired by famous courses, but no real club names, logos or tournament branding, and no copied holes.
- Keep the OpenStreetMap and USGS credits.
- Never trust the client with money. The server decides Cash.

## Coordinates
- 1 real meter = 2 studs, horizontally and vertically. North is -Z, east is +X.
- Spawn is at 0, 0.5, 0 on a flat plaza at height 0.
- Map covers X -560 to 680 and Z -432 to 1012.
- Pro shop frame: `CFrame.new(44.5, 5, 78.4) * CFrame.Angles(0, math.rad(-73.7), 0)`, scale 1.9. Local -X is the door side.
- Parking lot: origin 70, 9.2, 35; u axis (0.9718, 0, -0.2361); v axis (0.2361, 0, 0.9718).

## Terrain materials (recolored)
Grass = rough, LeafyGrass = fairway and range, Snow = greens and tees, Sand = bunkers, Mud = water beds, Ground = dirt, Asphalt = roads, Concrete = cart paths. Restoring the course can be done by changing these colors with `Terrain:SetMaterialColor`.

## How the moving things work
- Cars and golfers are drawn on each client from routes and the shared server clock, so everyone sees the same thing.
- `ServerScriptService.GolfTycoon` decides who arrives and pays. Each golfer is a Configuration in `ReplicatedStorage.GolfGame.Active`.
- Workspace attribute `CourseRating` (1-7) controls crowd size, prices and car traffic. Upgrades should only need to raise it.
- Every player in the server is paid for each golfer.
