# Golf Course Tycoon (Roblox)

A restoration tycoon: take a run-down golf course and turn it into a world-class one. The better the course gets, the more golfers come and the more money you make.

**Using Claude Code?** Open this folder and say: *"Read HANDOFF.md and tell me where we are."*

## Rebuilding the game from scratch

Stop the game, save a backup, then paste each file in `build/` into Studio's **Command Bar**, in number order. Wait for it to finish before running the next one.

| File | What it does | Safe to rerun? |
|---|---|---|
| `01-pro-shop.lua` | Run-down and restored shop | No, makes duplicates |
| `02-pro-shop-run-down.lua` | Broken roof, vines, junk | Only before 04 |
| `03-course-hills.lua` | Terrain, nine holes, range, trees | Yes, but **erases all terrain** and rebuilds `ValleyMap` |
| `04-pro-shop-move.lua` | Moves the shop beside the range | Yes |
| `05-parking-lot.lua` | Lot, driveway, moving cars | Yes |
| `06-golfers.lua` | Attendant, golfers, money, ball machine | Yes |
| `07-foliage.lua` | Leaves and shrubs | Yes |
| `08-walk-speed.lua` | Default walk speed 28 | Yes |
| `09-play-golf.lua` | Play the course: ball, clubs, power meter, scores. Turns the tycoon off | Yes |

After rerunning one, rerun the later ones that depend on it: after **03**, run 04–07; after **04**, run 05–06; after **05**, run 06.

Then add `studio-scripts/Rain.client.lua` by hand as a LocalScript (location is in its first line).

## Folders

- `build/`: current scripts. Use these.
- `studio-scripts/`: scripts to add to Studio by hand.
- `archive/`: older or replaced versions and the golf swing prototype.
- `tools/`: source templates and Python generators for 03 and 06, and the car traffic simulator. The Python needs Pillow. After editing a template, run the matching script from inside `tools/`.
- `docs/`: top-down previews.

## Credits required at release

- Layout data: © OpenStreetMap contributors, available under the ODbL (https://www.openstreetmap.org/copyright)
- Elevation data: USGS
