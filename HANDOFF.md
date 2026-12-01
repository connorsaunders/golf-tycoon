# Where we are

## The idea
Start with a run-down course and restore it into something spectacular. A better course brings in more golfers, who pay at the shop.

## Built so far (as scripts)
- Nine-hole run-down course on real elevation, with driving range, stream, dry pond and bridges
- Derelict pro shop beside the range, plus a restored version in `ServerStorage > Unlocks`
- Parking lot with moving cars, leafy trees and shrubs, rain, faster walking
- Shop attendant, paying golfers, range golfers with a ball machine, and Cash

## What is confirmed
- The users confirmed the deadly block, the first pro shop build and the first run-down pass.
- Everything else was checked only with generated previews and simulations, or not at all. **Ask which build scripts have actually been run in Studio and what worked.**

## Decisions
- Start very small: about one golfer a minute at rating 1.
- No upgrade buttons for now. A working version is in `archive/with-upgrades/`.
- Mini golf was removed.
- Preset holes rather than player-designed ones.

## Known gaps
- Cash and progress do not save
- Players cannot play golf on this map yet (the swing prototype is in `archive/`)
- Golfers are not solid, can overlap, and walk straight between holes
- Golfers do not step out of the cars
- The large numbers of parts and foliage have not been tested on phones

## Suggested next steps
1. Run the latest scripts and fix whatever breaks
2. Saving
3. A playable swing with one ball per player, using the hilly terrain
4. Upgrades that raise `CourseRating`
5. Choose a fictional course name and an original logo
