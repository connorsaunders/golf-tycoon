# Where we are

## The idea
Start with a run-down course and restore it into something spectacular. A better course brings in more golfers, who pay at the shop.

## Built so far (as scripts)
- Nine-hole run-down course on real elevation, with driving range, stream, dry pond and bridges
- Derelict pro shop beside the range, plus a restored version in `ServerStorage > Unlocks`
- Parking lot with moving cars, leafy trees and shrubs, rain, faster walking
- Shop attendant, paying golfers, range golfers with a ball machine, and Cash ($15 a round, one golfer a minute)
- Playable golf (`09-play-golf.lua`): one ball per player, Driver/Iron/Wedge/Putter, hold-click power meter aimed with the camera, landing ring, surface-based roll, water and out-of-bounds penalties, scores for all nine holes
- Golf bag on every player's back. Address the ball with E or a click: the player reaches into the bag (Draw), the club appears in hand, position locks, A/D aim. After the swing, or E to step away, the club goes back (Stow). The club is only in hand while addressing (`Holding` attribute, server welds it)
- 14 clubs (D, 3W, 5W, 4H, 5i-9i, PW, GW, SW, LW, putter), 70-250 yd carries. Z/X or the < > buttons switch; the game auto-picks the shortest club that reaches the pin. Distances must match between `CLUBS` in the server and client
- Yards and par on screen (and for scoring) are read from each hole's sign in `ValleyMap.HoleN` (first text with a number before "Y", and "PAR n"), so hand-edited signs in Studio are the truth. `HOLES` in the server is only the fallback
- Lies: full shots from the rough (terrain Grass) go 85% as far and from sand 70%, both with a small random miss up to `LIE_SPREAD` 2.5 degrees (usually much less). Putts are unaffected. The client shows the lie next to the club and shrinks the landing ring and auto club pick to match; `LIES` must match in server and client
- Overswing: releasing in the red part of the power bar (above `SWEET_SPOT` 0.85) sends the shot offline left or right at random, plus a curve the same way (`MAX_MISS_ANGLE`, `MAX_CURVE` in the server). Putts only push or pull a little. Each club's listed distance is reached at the white line (`SWEET_SPOT`); the red part adds up to `OVERSWING_BONUS` (10%) more. `OVERSWING_BONUS` must match in server and client
- Stance at address: feet level with the bottom of the ball, not the ground under the player (may float slightly). The client measures where the club head sits in the hand and places the player so the head is `HEAD_GAP` (0.15 studs) behind the ball, lifting the player if the head would go below the ball. The position is held every PreSimulation until the swing finishes, then the player drops back to the ground. Untested in Studio
- Wind: new random direction and speed (0-20 mph, mostly light) each hole, shifts a little after each shot. Pushes the ball only while it's in the air (`WIND_PUSH`, `MAX_WIND` in the server). Shown while addressing as a floating arrow (green/yellow/red by strength) and a readout under the top card. The landing ring does not include wind on purpose
- Ball cam toggle (C or the bottom-right button): the camera follows the ball after impact until it settles, otherwise the normal camera returns after the swing
- Animations are done in code by writing joint `Transform` every PreSimulation (after Roblox's animations), for Motor6D and AnimationConstraint, R15 and R6 (R6 has no elbows). Poses: `ADDRESS`, `TOP`, `FINISH`, `PUTT`, `BAG_REACH` in `GolfPlayClient`

## What is confirmed
- The users confirmed the deadly block, the first pro shop build and the first run-down pass.
- Everything else was checked only with generated previews and simulations, or not at all. **Ask which build scripts have actually been run in Studio and what worked.**

## Decisions
- Focus is now on playing the course. `09-play-golf.lua` switches the tycoon scripts off (not deleted); set `GolfTycoon` and `GolfersClient` Enabled to turn them back on.
- Start very small: about one golfer a minute at rating 1.
- No upgrade buttons for now. A working version is in `archive/with-upgrades/`.
- Mini golf was removed.
- Preset holes rather than player-designed ones.

## Known gaps
- Cash and progress do not save
- The golf ball's flight is moved by the server, so it may look a little jumpy. Mobile has no swing controls yet
- Mud (stream and pond beds) counts as water
- Golfers are not solid, can overlap, and walk straight between holes
- Golfers do not step out of the cars
- The large numbers of parts and foliage have not been tested on phones

## Suggested next steps
1. Run the latest scripts and fix whatever breaks
2. Saving
3. Tune club distances and roll in `09-play-golf.lua` after playing it
4. Upgrades that raise `CourseRating`
5. Choose a fictional course name and an original logo
