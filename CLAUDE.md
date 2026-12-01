# Project notes for Claude

Read `HANDOFF.md` first. This is a Roblox game two friends are building together with Team Create.

## How we work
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
