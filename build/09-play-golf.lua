-- Play the course: your own ball, a golf bag with 14 clubs, swing animations, ball cam and a scorecard for all nine holes.
-- Paste into the Studio Command Bar while the game is stopped. Run after 03-course-hills.lua. Safe to rerun.
-- Also turns off the tycoon (golfers and money) and the old swing prototype. They are switched off, not deleted.
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")

assert(workspace:FindFirstChild("ValleyMap"), "Run the course script (03) first")

for _, spot in {{RS, "GolfPlay"}, {SSS, "GolfPlayServer"}, {SPS, "GolfPlayClient"}, {workspace, "GolfBalls"}} do
	local item = spot[1]:FindFirstChild(spot[2])
	if item then item:Destroy() end
end

-- Tycoon off for now
for _, name in {"GolfTycoon"} do
	local s = SSS:FindFirstChild(name)
	if s then s.Enabled = false end
end
local golfersClient = SPS:FindFirstChild("GolfersClient")
if golfersClient then golfersClient.Enabled = false end
-- Old swing prototype used F too
for _, place in {SSS, SPS} do
	for _, s in place:GetDescendants() do
		if (s:IsA("Script") or s:IsA("LocalScript")) and s.Source:find("HitBall", 1, true) then s.Enabled = false end
	end
end

local folder = Instance.new("Folder")
folder.Name = "GolfPlay"
for _, name in {"Swing", "Action", "Anim", "Club"} do
	local e = Instance.new("RemoteEvent")
	e.Name = name
	e.Parent = folder
end
folder.Parent = RS

local server = Instance.new("Script")
server.Name = "GolfPlayServer"
server.Source = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local folder = game:GetService("ReplicatedStorage"):WaitForChild("GolfPlay")
local swingEvent = folder:WaitForChild("Swing")
local actionEvent = folder:WaitForChild("Action")
local animEvent = folder:WaitForChild("Anim")
local clubEvent = folder:WaitForChild("Club")
local V = Vector3.new
local Terrain = workspace.Terrain

-- Easy numbers to change
local GRAVITY = 40 -- for the ball in the air only
local REACH = 14 -- how close you must stand to hit your ball
local MAX_STROKES = 10 -- pick up after this many
local CUP_RADIUS = 1.9
local MAX_PUTT_SPEED = 60
-- 14 clubs. carry is in studs (about 1.83 studs per yard); angle is how high it launches.
local CLUBS = {
	["Driver"] = {carry = 458, angle = 13}, -- 250 yds
	["3 Wood"] = {carry = 412, angle = 15}, -- 225
	["5 Wood"] = {carry = 384, angle = 17}, -- 210
	["4 Hybrid"] = {carry = 357, angle = 19}, -- 195
	["5 Iron"] = {carry = 329, angle = 20}, -- 180
	["6 Iron"] = {carry = 311, angle = 22}, -- 170
	["7 Iron"] = {carry = 293, angle = 24}, -- 160
	["8 Iron"] = {carry = 275, angle = 27}, -- 150
	["9 Iron"] = {carry = 256, angle = 30}, -- 140
	["Pitching Wedge"] = {carry = 229, angle = 34}, -- 125
	["Gap Wedge"] = {carry = 201, angle = 38}, -- 110
	["Sand Wedge"] = {carry = 165, angle = 42}, -- 90
	["Lob Wedge"] = {carry = 128, angle = 48}, -- 70
	["Putter"] = {roll = 90},
}
local M = Enum.Material
-- keep: how much speed the ball keeps along the ground when it lands. slow: how fast it stops rolling.
local GROUND = {
	[M.Snow] = {keep = 0.2, slow = 12}, -- greens and tees
	[M.LeafyGrass] = {keep = 0.28, slow = 30}, -- fairways
	[M.Grass] = {keep = 0.12, slow = 60}, -- rough
	[M.Sand] = {keep = 0.02, slow = 200}, -- bunkers
	[M.Concrete] = {keep = 0.5, slow = 15},
	[M.Asphalt] = {keep = 0.5, slow = 15},
}
local OTHER = {keep = 0.2, slow = 40}
local HAZARD = {[M.Mud] = true, [M.Water] = true}
local MAP_MIN, MAP_MAX = V(-560, -300, -432), V(680, 2000, 1012)
-- Bad lies: hitting out of the rough or sand goes shorter and a little offline at random
local LIES = {
	[Enum.Material.Grass] = {distance = 0.85}, -- rough
	[Enum.Material.Sand] = {distance = 0.7}, -- bunker
}
local LIE_SPREAD = 2.5 -- most degrees offline from a bad lie (usually much less)
local SWEET_SPOT = 0.85 -- power above this (the red part of the bar) sends the ball offline
local OVERSWING_BONUS = 0.1 -- extra distance at 100% power (0.1 = +10%). Set to 0 for no bonus.
local MAX_MISS_ANGLE = 6 -- degrees offline at full power
local MAX_CURVE = 12 -- sideways curve at full power (studs per second, every second, in the air)
local MAX_WIND = 20 -- mph
local WIND_PUSH = 0.7 -- how hard each mph pushes a ball in the air (studs per second, every second)

-- {number, par, yards, tee x, tee z, green x, green z}
local HOLES = {
	{1, 4, 290, 255, 131, 483, 553},
	{2, 3, 116, 500, 604, 309, 697},
	{3, 3, 118, 270, 760, 161, 888},
	{4, 3, 208, 175, 761, 408, 521},
	{5, 5, 418, 266, 559, -259, 747},
	{6, 3, 150, -307, 684, -79, 692},
	{7, 3, 159, 23, 622, -105, 384},
	{8, 3, 123, -196, 233, -266, 27},
	{9, 4, 310, -347, -73, 132, -43},
}

-- Balls don't hit players or each other
for _, name in {"GolfBalls", "GolfPlayers"} do
	if not PhysicsService:IsCollisionGroupRegistered(name) then PhysicsService:RegisterCollisionGroup(name) end
end
PhysicsService:CollisionGroupSetCollidable("GolfBalls", "GolfBalls", false)
PhysicsService:CollisionGroupSetCollidable("GolfBalls", "GolfPlayers", false)

local balls = Instance.new("Folder")
balls.Name = "GolfBalls"
balls.Parent = workspace

local terrainOnly = RaycastParams.new()
terrainOnly.FilterType = Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances = {Terrain}
local ballRay = RaycastParams.new()
ballRay.FilterType = Enum.RaycastFilterType.Exclude
ballRay.FilterDescendantsInstances = {balls}
ballRay.CollisionGroup = "GolfBalls"
ballRay.RespectCanCollide = true
ballRay.IgnoreWater = false

local function groundAt(x, z)
	local hit = workspace:Raycast(V(x, 800, z), V(0, -1600, 0), terrainOnly)
	return hit and hit.Position or V(x, 0, z)
end
local function flatDist(a, b)
	return V(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
local function outOfMap(p)
	return p.X < MAP_MIN.X or p.Z < MAP_MIN.Z or p.Y < MAP_MIN.Y or p.X > MAP_MAX.X or p.Z > MAP_MAX.Z or p.Y > MAP_MAX.Y
end

local cups = {}
local function cupPos(n)
	if cups[n] then return cups[n] end
	local map = workspace:FindFirstChild("ValleyMap")
	local group = map and map:FindFirstChild("Hole" .. n)
	local cup = group and group:FindFirstChild("Cup")
	cups[n] = cup and cup.Position or groundAt(HOLES[n][6], HOLES[n][7])
	return cups[n]
end
-- The hole signs on the course are the source for yards and par, so editing a sign in Studio
-- also fixes the screen. If a sign can't be read, the numbers in HOLES are used instead.
local function readSign(n)
	local map = workspace:FindFirstChild("ValleyMap")
	local group = map and map:FindFirstChild("Hole" .. n)
	if not group then return end
	-- Labels on the HoleSign part come first, in case something else in the hole has a yardage on it
	local labels = {}
	for _, d in group:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextBox") then
			local onSign = d:FindFirstAncestor("HoleSign") ~= nil
			table.insert(labels, onSign and 1 or #labels + 1, d)
		end
	end
	for _, d in labels do
		-- Ignore line-break markup ("<br/>", a typed "\n") so a half-edited sign still reads
		local text = d.Text:upper():gsub("<[^>]*>", " "):gsub("\\N", " ")
		local yards = tonumber(text:match("(%d+)%s*Y")) -- "290 YDS", "290 YARDS", "290Y"
		if yards then return yards, tonumber(text:match("PAR%s*(%d)")), d end
	end
end
local logged = {}
local function holeYards(n)
	local yards, _, label = readSign(n)
	if not logged[n] then
		logged[n] = true
		if label then
			print(("[Golf] Hole %d: %d yds from %s"):format(n, yards, label:GetFullName()))
		else
			warn(("[Golf] Hole %d: couldn't read a yardage off the sign, using %d"):format(n, HOLES[n][3]))
		end
	end
	return yards or HOLES[n][3]
end
local function holeYards(n)
	return (readSign(n)) or HOLES[n][3]
end
local function holePar(n)
	local _, par = readSign(n)
	return par or HOLES[n][2]
end
local function teeSpot(n)
	return groundAt(HOLES[n][4], HOLES[n][5]) + V(0, 0.5, 0)
end

local state = {}
local rng = Random.new()

-- Wind: new for every hole, shifts a little after each shot. Stored as direction * mph.
local function setWind(player, s, dir, mph)
	s.wind = dir * math.floor(math.clamp(mph, 0, MAX_WIND) + 0.5)
	player:SetAttribute("Wind", s.wind)
end
local function newWind(player, s)
	local a = rng:NextNumber(0, math.pi * 2)
	setWind(player, s, V(math.cos(a), 0, math.sin(a)), MAX_WIND * rng:NextNumber() ^ 1.5)
end
local function shiftWind(player, s)
	local dir = s.wind.Magnitude > 0.1 and s.wind.Unit or V(1, 0, 0)
	setWind(player, s, CFrame.Angles(0, math.rad(rng:NextNumber(-15, 15)), 0) * dir, s.wind.Magnitude + rng:NextNumber(-2, 2))
end

local function tell(player, text, seconds)
	actionEvent:FireClient(player, "message", text, seconds)
end
local function updateInfo(player, s)
	local h = HOLES[s.hole]
	local score = 0
	for n, strokes in s.scores do score += strokes - holePar(n) end
	player:SetAttribute("GolfHole", h[1])
	player:SetAttribute("GolfPar", holePar(s.hole))
	player:SetAttribute("GolfYards", holeYards(s.hole))
	player:SetAttribute("GolfStrokes", s.strokes)
	player:SetAttribute("GolfScore", score)
	s.ball:SetAttribute("Cup", cupPos(s.hole))
end

local function restAt(s, pos)
	s.mode = "rest"
	s.ball.AssemblyLinearVelocity = Vector3.zero
	s.ball.AssemblyAngularVelocity = Vector3.zero
	s.ball.Anchored = true
	s.ball.CFrame = CFrame.new(pos)
	s.ball:SetAttribute("Resting", true)
	s.ball:SetAttribute("Done", false)
end

local function standBy(player, s)
	local char = player.Character
	if not (char and char:FindFirstChild("HumanoidRootPart")) then return end
	local pos = s.ball.Position
	local toCup = (cupPos(s.hole) - pos) * V(1, 0, 1)
	toCup = toCup.Magnitude > 0.1 and toCup.Unit or V(0, 0, -1)
	local stand = groundAt(pos.X - toCup.X * 5, pos.Z - toCup.Z * 5) + V(0, 3.5, 0)
	char:PivotTo(CFrame.lookAt(stand, stand + toCup))
	actionEvent:FireClient(player, "face", toCup)
end

local function startHole(player, s, n, teleport)
	s.hole = n
	s.strokes = 0
	newWind(player, s)
	s.from = teeSpot(n)
	restAt(s, s.from)
	updateInfo(player, s)
	if teleport then standBy(player, s) end
end

local NAMES = {[-3] = "Albatross!", [-2] = "Eagle!", [-1] = "Birdie!", [0] = "Par", [1] = "Bogey", [2] = "Double bogey"}
local function finishHole(player, s, text)
	s.mode = "holed"
	s.ball:SetAttribute("Resting", false)
	s.ball:SetAttribute("Done", true)
	s.scores[s.hole] = s.strokes
	updateInfo(player, s)
	if s.hole == 9 then
		local total, par = 0, 0
		for n, strokes in s.scores do
			total += strokes
			par += holePar(n)
		end
		local diff = total - par
		text ..= string.format("\nRound over: %d (%s)", total, diff == 0 and "E" or diff > 0 and "+" .. diff or tostring(diff))
	end
	tell(player, text)
	-- Stay here until the player presses the Next hole button
end
local function advance(player, s)
	local nextHole = s.hole % 9 + 1
	if nextHole == 1 then s.scores = {} end
	startHole(player, s, nextHole, true)
end

local function holed(player, s)
	restAt(s, cupPos(s.hole))
	local diff = s.strokes - holePar(s.hole)
	finishHole(player, s, s.strokes == 1 and "HOLE IN ONE!!" or NAMES[diff] or ("+" .. diff))
end

local function checkPickUp(player, s)
	if s.mode == "rest" and s.strokes >= MAX_STROKES then
		finishHole(player, s, "Picked up after " .. MAX_STROKES)
	end
end

local function penalty(player, s, text)
	s.strokes += 1
	restAt(s, s.from)
	updateInfo(player, s)
	tell(player, text)
	checkPickUp(player, s)
end

local function launch(s, velocity)
	s.ball.Anchored = false
	s.ball:SetNetworkOwner(nil)
	s.ball.AssemblyLinearVelocity = velocity
	s.ball.AssemblyAngularVelocity = Vector3.zero
	s.mode = "roll"
	s.still = 0
	s.timer = 0
end

swingEvent.OnServerEvent:Connect(function(player, dir, power, clubName)
	local s = state[player]
	local club = type(clubName) == "string" and CLUBS[clubName]
	if not s or s.mode ~= "rest" or not club then return end
	if typeof(dir) ~= "Vector3" or type(power) ~= "number" or power ~= power then return end
	local flat = V(dir.X, 0, dir.Z)
	if not (flat.Magnitude > 0.01 and flat.Magnitude < 1e6) then return end
	flat = flat.Unit
	power = math.clamp(power, 0.02, 1)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - s.ball.Position).Magnitude > REACH then return end

	s.strokes += 1
	s.from = s.ball.Position
	s.ball:SetAttribute("Resting", false)
	updateInfo(player, s)
	-- Swinging too hard: the ball starts offline and curves further the same way
	local over = math.max(power - SWEET_SPOT, 0) / (1 - SWEET_SPOT)
	-- The edge of the sweet spot (white line) gives the club's full distance; the red part adds a small bonus
	local shot = over > 0 and 1 + over * OVERSWING_BONUS or power / SWEET_SPOT
	s.curve = Vector3.zero
	if over > 0 then
		local side = rng:NextNumber() < 0.5 and -1 or 1 -- 1 = right, -1 = left
		local miss = MAX_MISS_ANGLE * over ^ 1.5 * (club.roll and 0.5 or 1)
		flat = CFrame.Angles(0, -side * math.rad(miss), 0) * flat
		if not club.roll then s.curve = flat:Cross(Vector3.yAxis) * side * MAX_CURVE * over end
		tell(player, "Swung too hard!", 1)
	end
	if club.roll then
		local under = workspace:Raycast(s.ball.Position, V(0, -2, 0), ballRay)
		local slow = (under and GROUND[under.Material] or OTHER).slow
		launch(s, flat * math.min(math.sqrt(2 * slow * club.roll * shot), MAX_PUTT_SPEED))
	else
		local under = workspace:Raycast(s.ball.Position, V(0, -2, 0), ballRay)
		local lie = under and under.Instance == Terrain and LIES[under.Material]
		local distance = lie and lie.distance or 1
		if lie then
			-- Two random numbers subtracted: small misses are common, big ones rare
			flat = CFrame.Angles(0, math.rad((rng:NextNumber() - rng:NextNumber()) * LIE_SPREAD), 0) * flat
		end
		local a = math.rad(club.angle)
		local speed = math.sqrt(club.carry * shot * distance * GRAVITY / math.sin(2 * a))
		s.vel = flat * speed * math.cos(a) + V(0, speed * math.sin(a), 0)
		s.mode = "flight"
		s.timer = 0
	end
end)

local lastAction = {}
actionEvent.OnServerEvent:Connect(function(player, what)
	local s = state[player]
	if not s or os.clock() - (lastAction[player] or 0) < 0.4 then return end
	lastAction[player] = os.clock()
	if what == "goto" then
		if s.mode ~= "flight" then standBy(player, s) end
	elseif what == "drop" then
		if s.mode == "rest" or s.mode == "roll" then penalty(player, s, "Replaying the shot. +1 stroke") end
	elseif what == "advance" then
		if s.mode == "holed" then advance(player, s) end
	elseif what == "next" or what == "prev" then
		if s.mode ~= "flight" then
			startHole(player, s, what == "next" and s.hole % 9 + 1 or (s.hole + 7) % 9 + 1, true)
		end
	end
end)

local function stepFlight(player, s, dt)
	s.timer += dt
	local from = s.ball.Position
	s.vel += (V(0, -GRAVITY, 0) + s.wind * WIND_PUSH + s.curve) * dt
	local move = s.vel * dt
	local hit = workspace:Raycast(from, move + move.Unit * 0.5, ballRay)
	if not hit then
		local to = from + move
		if outOfMap(to) or s.timer > 15 then return penalty(player, s, "Out of bounds! +1 stroke") end
		s.ball.CFrame = CFrame.new(to)
		return
	end
	if HAZARD[hit.Material] then return penalty(player, s, "In the water! +1 stroke") end
	if flatDist(hit.Position, cupPos(s.hole)) < CUP_RADIUS then return holed(player, s) end
	local n = hit.Normal
	local vn = n * s.vel:Dot(n)
	local vt = s.vel - vn
	local onTerrain = hit.Instance == Terrain
	local keep = onTerrain and (GROUND[hit.Material] or OTHER).keep or 0.5
	s.ball.CFrame = CFrame.new(hit.Position + n * 0.55)
	launch(s, vt * keep - vn * (onTerrain and 0.25 or 0.45))
end

local function stepRoll(player, s, dt)
	s.timer += dt
	local ball = s.ball
	local pos = ball.Position
	if outOfMap(pos) then return penalty(player, s, "Out of bounds! +1 stroke") end
	local v = ball.AssemblyLinearVelocity
	local speed = V(v.X, 0, v.Z).Magnitude
	local cup = cupPos(s.hole)
	if flatDist(pos, cup) < CUP_RADIUS and math.abs(pos.Y - cup.Y) < 3 and speed < 45 then return holed(player, s) end
	local under = workspace:Raycast(pos, V(0, -1.2, 0), ballRay)
	if under then
		if HAZARD[under.Material] then return penalty(player, s, "In the water! +1 stroke") end
		if speed > 0 then
			local keep = math.max(speed - (GROUND[under.Material] or OTHER).slow * dt, 0) / speed
			ball.AssemblyLinearVelocity = V(v.X * keep, v.Y, v.Z * keep)
		end
	end
	s.still = (under and speed < 0.8) and s.still + dt or 0
	if s.still > 0.4 or s.timer > 25 then
		restAt(s, ball.Position)
		shiftWind(player, s)
		checkPickUp(player, s)
	end
end

RunService.Heartbeat:Connect(function(dt)
	for player, s in state do
		if s.mode == "flight" then
			stepFlight(player, s, dt)
		elseif s.mode == "roll" then
			stepRoll(player, s, dt)
		end
	end
end)

-- The club in your hands
local HEADS = {
	wood = {head = V(0.4, 0.35, 0.75), color = Color3.fromRGB(35, 35, 40)},
	hybrid = {head = V(0.3, 0.32, 0.6), color = Color3.fromRGB(70, 70, 80)},
	iron = {head = V(0.12, 0.38, 0.6), color = Color3.fromRGB(190, 195, 200)},
	wedge = {head = V(0.12, 0.45, 0.55), color = Color3.fromRGB(170, 145, 115)},
	putter = {head = V(0.3, 0.2, 0.65), color = Color3.fromRGB(150, 150, 160)},
}
local CLUB_ORDER = { -- {name, kind, shaft length}
	{"Driver", "wood", 3.8}, {"3 Wood", "wood", 3.7}, {"5 Wood", "wood", 3.65}, {"4 Hybrid", "hybrid", 3.6},
	{"5 Iron", "iron", 3.6}, {"6 Iron", "iron", 3.58}, {"7 Iron", "iron", 3.55}, {"8 Iron", "iron", 3.52}, {"9 Iron", "iron", 3.5},
	{"Pitching Wedge", "wedge", 3.48}, {"Gap Wedge", "wedge", 3.46}, {"Sand Wedge", "wedge", 3.44}, {"Lob Wedge", "wedge", 3.42},
	{"Putter", "putter", 3.3},
}
local CLUB_LOOK = {}
for _, c in CLUB_ORDER do
	CLUB_LOOK[c[1]] = {length = c[3], head = HEADS[c[2]].head, color = HEADS[c[2]].color, kind = c[2]}
end
local CLUB_TILT = math.rad(35) -- shaft points this much further forward than the arm
local HEAD_TURN = math.rad(-50) -- lays the head flat on the ground at address
local function weldPiece(model, anchor, base, name, size, offset, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.Color = color
	p.Material = material
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
	p.CFrame = anchor.CFrame * base * offset
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.C0 = anchor, p, base * offset
	weld.Parent = p
	p.Parent = model
	return p
end

-- The club only appears in your hand while you're over the ball
local function holdClub(player)
	local char = player.Character
	local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
	if not hand then return end
	local old = char:FindFirstChild("GolfClub")
	if old then old:Destroy() end
	if not player:GetAttribute("Holding") then return end
	local clubName = CLUB_LOOK[player:GetAttribute("GolfClub")] and player:GetAttribute("GolfClub") or "Driver"
	local look = CLUB_LOOK[clubName]
	local base = (hand.Name == "RightHand" and CFrame.new() or CFrame.new(0, -1, 0)) * CFrame.Angles(CLUB_TILT, 0, 0)
	local model = Instance.new("Model")
	model.Name = "GolfClub"
	model:SetAttribute("Club", clubName) -- lets the client tell which club is in your hands
	local len, head = look.length, look.head
	weldPiece(model, hand, base, "Grip", V(0.18, 0.8, 0.18), CFrame.new(0, -0.2, 0), Color3.fromRGB(30, 30, 30), Enum.Material.Fabric)
	weldPiece(model, hand, base, "Shaft", V(0.08, len, 0.08), CFrame.new(0, -len / 2, 0), Color3.fromRGB(205, 205, 210), Enum.Material.Metal)
	weldPiece(model, hand, base, "Head", head, CFrame.new(0, -len, 0) * CFrame.Angles(HEAD_TURN, 0, 0) * CFrame.new(0, head.Y / 2 - 0.05, -head.Z / 2 + 0.05), look.color, Enum.Material.Metal)
	model.Parent = char
end

-- Golf bag on your back, club heads poking out over the right shoulder
local BAG_COLOR = Color3.fromRGB(125, 30, 38)
local function wearBag(char)
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not torso then return end
	local old = char:FindFirstChild("GolfBag")
	if old then old:Destroy() end
	local bag = Instance.new("Model")
	bag.Name = "GolfBag"
	local base = CFrame.new(0, -0.2, 1.05) * CFrame.Angles(0, 0, math.rad(-25))
	local upright = CFrame.Angles(0, 0, math.rad(90)) -- cylinders lie along X; stand them up
	local trim = Color3.fromRGB(230, 225, 215)
	weldPiece(bag, torso, base, "Body", V(3, 1.1, 1.1), upright, BAG_COLOR, Enum.Material.Fabric, Enum.PartType.Cylinder)
	weldPiece(bag, torso, base, "Rim", V(0.3, 1.25, 1.25), CFrame.new(0, 1.5, 0) * upright, trim, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	weldPiece(bag, torso, base, "Base", V(0.3, 1.2, 1.2), CFrame.new(0, -1.5, 0) * upright, trim, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	weldPiece(bag, torso, base, "Pocket", V(0.5, 1.3, 0.25), CFrame.new(0, -0.2, 0.6), Color3.fromRGB(95, 22, 30), Enum.Material.Fabric)
	-- All 14 club tops in rows: woods (tallest) nearest your back, then irons, wedges and putter
	for i, c in CLUB_ORDER do
		local look = CLUB_LOOK[c[1]]
		local slot = i - 1
		local x, z = -0.33 + (slot % 4) * 0.22, -0.3 + math.floor(slot / 4) * 0.2
		local up = look.kind == "wood" and 2.75 or look.kind == "hybrid" and 2.6 or 2.45
		weldPiece(bag, torso, base, c[1] .. " Shaft", V(0.07, up - 1.3, 0.07), CFrame.new(x, 1.3 + (up - 1.3) / 2, z), Color3.fromRGB(205, 205, 210), Enum.Material.Metal)
		weldPiece(bag, torso, base, c[1] .. " Top", look.head * 0.6, CFrame.new(x, up + 0.1, z) * CFrame.Angles(math.rad(90), 0, 0), look.color, Enum.Material.Metal)
	end
	bag.Parent = char
end

clubEvent.OnServerEvent:Connect(function(player, name, holding)
	if type(name) == "string" and CLUB_LOOK[name] then player:SetAttribute("GolfClub", name) end
	if type(holding) == "boolean" then player:SetAttribute("Holding", holding) end
	holdClub(player)
end)

-- Tell everyone to play an animation so they all see it
local ANIM_KINDS = {Swing = true, Draw = true, Stow = true}
local lastAnim = {}
animEvent.OnServerEvent:Connect(function(player, kind, name, strength)
	if not ANIM_KINDS[kind] or type(name) ~= "string" or not CLUB_LOOK[name] then return end
	if type(strength) ~= "number" or strength ~= strength then return end
	if os.clock() - (lastAnim[player] or 0) < 0.15 then return end
	lastAnim[player] = os.clock()
	animEvent:FireAllClients(player, kind, name, math.clamp(strength, 0, 1))
end)

-- Players
local function tagCharacter(char)
	local function tag(d)
		if d:IsA("BasePart") then d.CollisionGroup = "GolfPlayers" end
	end
	for _, d in char:GetDescendants() do tag(d) end
	char.DescendantAdded:Connect(tag)
end

local function makeBall(player)
	local ball = Instance.new("Part")
	ball.Name = player.Name .. "_Ball"
	ball.Shape = Enum.PartType.Ball
	ball.Size = V(1, 1, 1)
	ball.Color = Color3.fromRGB(250, 250, 250)
	ball.Material = Enum.Material.SmoothPlastic
	-- No friction: the script decides how fast it slows on each surface
	ball.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0.3, 100, 1)
	ball.CollisionGroup = "GolfBalls"
	ball.Anchored = true
	ball:SetAttribute("Owner", player.UserId)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V(0, 0.25, 0), V(0, -0.25, 0)
	a0.Parent, a1.Parent = ball, ball
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a0, a1
	trail.Lifetime = 0.7
	trail.FaceCamera = true
	trail.Transparency = NumberSequence.new(0.3, 1)
	trail.Parent = ball
	ball.Parent = balls
	return ball
end

local function playerAdded(player)
	if state[player] then return end
	local s = {ball = makeBall(player), scores = {}, hole = 1, strokes = 0}
	state[player] = s
	startHole(player, s, 1, false)
	local function spawned(char)
		tagCharacter(char)
		task.spawn(function()
			if char:WaitForChild("UpperTorso", 5) or char:FindFirstChild("Torso") then
				player:SetAttribute("Holding", false)
				wearBag(char)
				holdClub(player)
			end
		end)
	end
	player.CharacterAdded:Connect(spawned)
	if player.Character then spawned(player.Character) end
end
Players.PlayerAdded:Connect(playerAdded)
for _, player in Players:GetPlayers() do playerAdded(player) end
Players.PlayerRemoving:Connect(function(player)
	local s = state[player]
	state[player] = nil
	lastAction[player] = nil
	lastAnim[player] = nil
	if s then s.ball:Destroy() end
end)
]==]
server.Parent = SSS

local client = Instance.new("LocalScript")
client.Name = "GolfPlayClient"
client.Source = [==[
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local folder = game:GetService("ReplicatedStorage"):WaitForChild("GolfPlay")
local swingEvent = folder:WaitForChild("Swing")
local actionEvent = folder:WaitForChild("Action")
local animEvent = folder:WaitForChild("Anim")
local clubEvent = folder:WaitForChild("Club")
local player = Players.LocalPlayer
local ball = workspace:WaitForChild("GolfBalls"):WaitForChild(player.Name .. "_Ball")
local V = Vector3.new

-- Must match the server's distances. stand = studs from the ball to you; size = how big the swing is
local CLUBS = {
	{name = "Driver", short = "D", carry = 458, kind = "wood", stand = 3.8, size = 1},
	{name = "3 Wood", short = "3W", carry = 412, kind = "wood", stand = 3.75, size = 1},
	{name = "5 Wood", short = "5W", carry = 384, kind = "wood", stand = 3.7, size = 0.97},
	{name = "4 Hybrid", short = "4H", carry = 357, kind = "hybrid", stand = 3.65, size = 0.95},
	{name = "5 Iron", short = "5i", carry = 329, kind = "iron", stand = 3.62, size = 0.93},
	{name = "6 Iron", short = "6i", carry = 311, kind = "iron", stand = 3.6, size = 0.92},
	{name = "7 Iron", short = "7i", carry = 293, kind = "iron", stand = 3.58, size = 0.9},
	{name = "8 Iron", short = "8i", carry = 275, kind = "iron", stand = 3.56, size = 0.88},
	{name = "9 Iron", short = "9i", carry = 256, kind = "iron", stand = 3.54, size = 0.85},
	{name = "Pitching Wedge", short = "PW", carry = 229, kind = "wedge", stand = 3.52, size = 0.8},
	{name = "Gap Wedge", short = "GW", carry = 201, kind = "wedge", stand = 3.5, size = 0.75},
	{name = "Sand Wedge", short = "SW", carry = 165, kind = "wedge", stand = 3.48, size = 0.7},
	{name = "Lob Wedge", short = "LW", carry = 128, kind = "wedge", stand = 3.46, size = 0.65},
	{name = "Putter", short = "P", roll = 90, kind = "putter", stand = 3.3, size = 1},
}
local STUDS_PER_YARD = 1.83
local REACH = 14
local CHARGE_TIME = 1.1 -- seconds from empty to full power
local TURN_SPEED = 50 -- degrees a second when aiming with A/D or the arrow keys
local LEFT_KEYS = {Enum.KeyCode.A, Enum.KeyCode.Left}
local RIGHT_KEYS = {Enum.KeyCode.D, Enum.KeyCode.Right}
local UP_KEYS = {Enum.KeyCode.W, Enum.KeyCode.Up}
local DOWN_KEYS = {Enum.KeyCode.S, Enum.KeyCode.Down}
local VIEW_SPEED = 0.8 -- how fast W/S raise and lower the aiming camera
local viewHeight, viewTarget = 0, 0 -- 0 = low behind the ball, 1 = high looking down the hole

local club, charging, chargeStart, power, aimDir = 1, false, 0, 0, V(0, 0, -1)
local swinging, drawing, aimLocked, savedSpeed = false, false, false, nil
local stanceCF = nil -- where you're standing over the ball; held right through the swing
local ballCam = true -- follow the ball after you hit it (C or the button switches it)
local followBall, followStart, followRestAt, lastBallPos, lastBallDir, camDir = false, 0, nil, nil, nil, nil
local addressCam = false -- camera sits behind the ball while you're addressing it
local terrainOnly = RaycastParams.new()
terrainOnly.FilterType = Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances = {workspace.Terrain}

-- Screen
local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local gui = make("ScreenGui", {Name = "GolfHUD", ResetOnSpawn = false, IgnoreGuiInset = false})
local dark = Color3.fromRGB(20, 45, 30)
local white = Color3.new(1, 1, 1)
local card = make("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.new(0, 400, 0, 60), BackgroundColor3 = dark, BackgroundTransparency = 0.2}, gui)
make("UICorner", {}, card)
local line1 = make("TextLabel", {Position = UDim2.new(0, 40, 0, 4), Size = UDim2.new(1, -80, 0, 28), BackgroundTransparency = 1, TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true}, card)
local line2 = make("TextLabel", {Position = UDim2.new(0, 40, 0, 32), Size = UDim2.new(1, -80, 0, 22), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(215, 230, 205), Font = Enum.Font.Gotham, TextScaled = true}, card)
local function holeButton(text, x, action)
	local b = make("TextButton", {Text = text, Position = UDim2.new(x, x == 0 and 6 or -36, 0, 15), Size = UDim2.new(0, 30, 0, 30), BackgroundColor3 = Color3.fromRGB(60, 95, 70), TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true}, card)
	make("UICorner", {}, b)
	b.Activated:Connect(function() actionEvent:FireServer(action) end)
end
holeButton("<", 0, "prev")
holeButton(">", 1, "next")

local bottom = make("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(0, 420, 0, 92), BackgroundColor3 = dark, BackgroundTransparency = 0.2}, gui)
make("UICorner", {}, bottom)
local clubLabel = make("TextLabel", {Position = UDim2.new(0, 40, 0, 6), Size = UDim2.new(1, -80, 0, 24), BackgroundTransparency = 1, TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true}, bottom)
local clubButtons = {}
for i, text in {"<", ">"} do
	local b = make("TextButton", {Text = text, Position = UDim2.new(i - 1, i == 1 and 8 or -34, 0, 4), Size = UDim2.new(0, 26, 0, 26), BackgroundColor3 = Color3.fromRGB(60, 95, 70), TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true}, bottom)
	make("UICorner", {}, b)
	clubButtons[i] = b
end
local bar = make("Frame", {Position = UDim2.new(0, 20, 0, 36), Size = UDim2.new(1, -40, 0, 18), BackgroundColor3 = Color3.fromRGB(40, 40, 40)}, bottom)
make("UICorner", {}, bar)
local SWEET_SPOT = 0.85 -- must match the server: past this the shot goes left or right
local OVERSWING_BONUS = 0.1 -- must match the server: extra distance at 100% power
-- Must match the server: how far shots go from the rough and sand
local LIES = {
	[Enum.Material.Grass] = {name = "Rough", distance = 0.85},
	[Enum.Material.Sand] = {name = "Sand", distance = 0.7},
}
local function currentLie()
	local under = workspace:Raycast(ball.Position, V(0, -3, 0), terrainOnly)
	return under and LIES[under.Material]
end
local POWER_COLOR, DANGER_COLOR = Color3.fromRGB(240, 200, 60), Color3.fromRGB(230, 70, 60)
make("Frame", {Position = UDim2.fromScale(SWEET_SPOT, 0), Size = UDim2.fromScale(1 - SWEET_SPOT, 1), BackgroundColor3 = DANGER_COLOR, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 1}, bar)
local fill = make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = POWER_COLOR, ZIndex = 2}, bar)
make("Frame", {Position = UDim2.new(SWEET_SPOT, -1, 0, -3), Size = UDim2.new(0, 3, 1, 6), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 3}, bar)
make("UICorner", {}, fill)
local hint = make("TextLabel", {Position = UDim2.new(0, 10, 0, 60), Size = UDim2.new(1, -20, 0, 26), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(200, 215, 195), Font = Enum.Font.Gotham, TextScaled = true, TextWrapped = true}, bottom)
local message = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.35), Size = UDim2.new(0, 520, 0, 110), BackgroundTransparency = 1, TextColor3 = white, TextStrokeTransparency = 0.3, Font = Enum.Font.GothamBlack, TextScaled = true, Visible = false}, gui)
local nextButton = make("TextButton", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -116), Size = UDim2.new(0, 300, 0, 46), BackgroundColor3 = Color3.fromRGB(60, 140, 80), TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true, Visible = false}, gui)
make("UICorner", {}, nextButton)
nextButton.Activated:Connect(function() actionEvent:FireServer("advance") end)
local camButton = make("TextButton", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.new(0, 170, 0, 40), BackgroundColor3 = dark, BackgroundTransparency = 0.2, TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true}, gui)
make("UICorner", {}, camButton)
local function toggleBallCam()
	ballCam = not ballCam
	camButton.Text = ballCam and "  Ball cam: ON (C)  " or "  Ball cam: OFF (C)  "
	if not ballCam and followBall then
		followBall = false
		if not addressCam then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
	end
end
ballCam = not ballCam
toggleBallCam()
camButton.Activated:Connect(toggleBallCam)
gui.Parent = player:WaitForChild("PlayerGui")

-- Aim line and landing ring (only you see them)
local function marker(size, shape)
	return make("Part", {Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 230, 90), Transparency = 0.35, Size = size, Shape = shape})
end
local aimLine = marker(V(0.25, 0.1, 10), Enum.PartType.Block)
local ring = marker(V(0.15, 6, 6), Enum.PartType.Cylinder)
-- Wind arrow over the ball and a readout, shown while you're addressing the ball
local function windPart(size)
	return make("Part", {Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Transparency = 0.15, Size = size})
end
local windShaft = windPart(V(0.35, 0.35, 4))
local windHeads = {windPart(V(0.35, 0.35, 1.6)), windPart(V(0.35, 0.35, 1.6))}
local windLabel = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.new(0, 340, 0, 32), BackgroundColor3 = dark, BackgroundTransparency = 0.2, TextColor3 = white, Font = Enum.Font.GothamBold, TextScaled = true, Visible = false}, gui)
make("UICorner", {}, windLabel)
local function windColor(mph)
	return mph < 6 and Color3.fromRGB(120, 220, 120) or mph < 13 and Color3.fromRGB(240, 200, 60) or Color3.fromRGB(235, 90, 70)
end
local function showWind(visible)
	local wind = player:GetAttribute("Wind")
	local mph = typeof(wind) == "Vector3" and wind.Magnitude or 0
	windLabel.Visible = visible
	local parent = (visible and mph >= 1) and workspace.CurrentCamera or nil
	windShaft.Parent = parent
	for _, h in windHeads do h.Parent = parent end
	if not visible then return end
	if mph < 1 then
		windLabel.Text = "  WIND  calm  "
		windLabel.TextColor3 = windColor(0)
		return
	end
	local dir = wind.Unit
	local along = dir:Dot(aimDir)
	local across = dir:Dot(aimDir:Cross(Vector3.yAxis))
	local words = along > 0.7 and "helping (tailwind)" or along < -0.7 and "into you (headwind)" or across > 0 and "left to right" or "right to left"
	windLabel.Text = string.format("  WIND  %d mph  %s  ", math.floor(mph + 0.5), words)
	windLabel.TextColor3 = windColor(mph)
	-- Arrow floats above the line of the shot, pointing where the wind blows; longer = stronger
	local len = 2 + mph * 0.35
	local center = ball.Position + aimDir * 8 + V(0, 5, 0)
	windShaft.Size = V(0.35, 0.35, len)
	windShaft.CFrame = CFrame.lookAt(center, center + dir)
	local tip = center + dir * len / 2
	for i, h in windHeads do
		local back = CFrame.Angles(0, math.rad(i == 1 and 150 or -150), 0) * dir
		local mid = tip + back * 0.7
		h.CFrame = CFrame.lookAt(mid, mid + back)
	end
	for _, p in {windShaft, windHeads[1], windHeads[2]} do p.Color = windColor(mph) end
end

make("Highlight", {FillColor = Color3.fromRGB(255, 230, 90), FillTransparency = 0.6, OutlineColor = white, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop}, ball)

local function distanceToPin()
	local cup = ball:GetAttribute("Cup")
	return cup and V(cup.X - ball.Position.X, 0, cup.Z - ball.Position.Z).Magnitude or 0
end
local function rootPart()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end
local function canSwing()
	local root = rootPart()
	return not swinging and ball:GetAttribute("Resting") and root and (root.Position - ball.Position).Magnitude <= REACH
end

-- Animations, done in code. Angles are degrees {x, y, z} added to each joint.
-- x tips forward, y turns, z moves sideways. Change these to change the look.
local SWING_TIMES = { -- seconds for the backswing, downswing and follow-through
	wood = {back = 0.75, down = 0.25, follow = 0.45},
	hybrid = {back = 0.7, down = 0.25, follow = 0.42},
	iron = {back = 0.65, down = 0.25, follow = 0.4},
	wedge = {back = 0.55, down = 0.25, follow = 0.35},
	putter = {back = 0.45, down = 0.35, follow = 0.35},
}
local SWINGS, STAND = {}, {}
for _, c in CLUBS do
	local times = SWING_TIMES[c.kind]
	SWINGS[c.name] = {back = times.back, down = times.down, follow = times.follow, size = c.size, putt = c.kind == "putter"}
	STAND[c.name] = c.stand
end
local HOLD = 0.5 -- seconds to hold the finish
local DRAW_TIME, STOW_TIME, BAG_MOMENT = 0.7, 0.6, 0.3 -- reaching into the bag; the club appears or goes at BAG_MOMENT
local ADDRESS = {Waist = {-20, 0, 0}, Neck = {-10, 0, 0}, RightShoulder = {35, 0, -25}, LeftShoulder = {35, 0, 25}, RightElbow = {0, 0, 0}, LeftElbow = {0, 0, 0}}
local TOP = {Waist = {-15, -75, 0}, Neck = {-10, 55, 0}, RightShoulder = {105, 0, -10}, LeftShoulder = {100, 0, 35}, RightElbow = {70, 0, 0}, LeftElbow = {5, 0, 0}}
local FINISH = {Waist = {-5, 85, 0}, Neck = {0, -20, 0}, RightShoulder = {110, 0, -35}, LeftShoulder = {105, 0, 10}, RightElbow = {5, 0, 0}, LeftElbow = {70, 0, 0}}
local PUTT = {Waist = {-30, 0, 0}, Neck = {-15, 0, 0}, RightShoulder = {25, 0, -22}, LeftShoulder = {25, 0, 22}, RightElbow = {10, 0, 0}, LeftElbow = {10, 0, 0}}
local BAG_REACH = {Waist = {0, -15, 0}, Neck = {0, -35, 0}, RightShoulder = {150, 0, 25}, LeftShoulder = {10, 0, 0}, RightElbow = {100, 0, 0}, LeftElbow = {0, 0, 0}}
-- Where each joint lives: R15 first, then R6 (R6 has no elbows)
local JOINTS = {
	Waist = {{"UpperTorso", "Waist"}, {"HumanoidRootPart", "RootJoint"}},
	Neck = {{"Head", "Neck"}, {"Torso", "Neck"}},
	RightShoulder = {{"RightUpperArm", "RightShoulder"}, {"Torso", "Right Shoulder"}},
	LeftShoulder = {{"LeftUpperArm", "LeftShoulder"}, {"Torso", "Left Shoulder"}},
	RightElbow = {{"RightLowerArm", "RightElbow"}},
	LeftElbow = {{"LeftLowerArm", "LeftElbow"}},
}

local function blendPose(a, b, t)
	local out = {}
	for joint, from in a do
		local to = b[joint]
		out[joint] = {from[1] + (to[1] - from[1]) * t, from[2] + (to[2] - from[2]) * t, from[3] + (to[3] - from[3]) * t}
	end
	return out
end
local function addressPose(name)
	return SWINGS[name].putt and PUTT or ADDRESS
end
-- p: -1 top of backswing, 0 over the ball, 1 finish
local function swingPose(name, p, strength)
	if SWINGS[name].putt then
		local shift = -p * (8 + 22 * strength) -- arms rock toward the back foot, then through
		local pose = blendPose(PUTT, PUTT, 0)
		pose.RightShoulder[3] += shift
		pose.LeftShoulder[3] += shift
		return pose
	end
	return p < 0 and blendPose(ADDRESS, TOP, -p) or blendPose(ADDRESS, FINISH, p)
end
local function impactTime(name)
	local sw = SWINGS[name]
	return sw.back + sw.down
end
-- Where the swing is at time t: returns p, weight (0 = normal pose, 1 = full pose), finished
local function swingTimeline(name, strength, t)
	local sw = SWINGS[name]
	local top = sw.putt and 1 or sw.size * (0.55 + 0.45 * strength)
	local finish = sw.putt and 1 or math.max(top, 0.75)
	if t < sw.back then return -top * math.sin(t / sw.back * math.pi / 2), 1 end
	t -= sw.back
	if t < sw.down then local k = t / sw.down return -top * (1 - k * k), 1 end
	t -= sw.down
	if t < sw.follow then return finish * math.sin(t / sw.follow * math.pi / 2), 1 end
	t -= sw.follow + HOLD
	if t < 0 then return finish, 1 end
	if t < 0.3 then return finish, 1 - t / 0.3 end
	return finish, 0, true
end
-- Every animation: Swing, Draw (club out of the bag), Stow (club back in), Hold (standing over the ball)
local function clipPose(a, t)
	if a.kind == "Swing" then
		local p, weight, finished = swingTimeline(a.name, a.strength, t)
		return swingPose(a.name, p, a.strength), weight, finished
	elseif a.kind == "Draw" then
		if t < BAG_MOMENT then return BAG_REACH, t / BAG_MOMENT end
		if t < DRAW_TIME then return blendPose(BAG_REACH, addressPose(a.name), (t - BAG_MOMENT) / (DRAW_TIME - BAG_MOMENT)), 1 end
		return addressPose(a.name), 1, true
	elseif a.kind == "Stow" then
		if t < BAG_MOMENT then
			if a.strength > 0.5 then return blendPose(addressPose(a.name), BAG_REACH, t / BAG_MOMENT), 1 end
			return BAG_REACH, t / BAG_MOMENT
		end
		if t < STOW_TIME then return BAG_REACH, 1 - (t - BAG_MOMENT) / (STOW_TIME - BAG_MOMENT) end
		return BAG_REACH, 0, true
	end
	return addressPose(a.name), 1
end

local function findJoint(char, joint)
	for _, spot in JOINTS[joint] do
		local part = char:FindFirstChild(spot[1])
		local j = part and part:FindFirstChild(spot[2])
		if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then return j end
	end
end
-- Poses are written every frame after Roblox's own animations, so they win
local posed = {} -- character -> {joint = rotation}
local function applyPose(char, pose, weight)
	local out = {}
	for joint in JOINTS do
		local a = pose[joint]
		local j = a and findJoint(char, joint)
		if j then
			local turn = CFrame.Angles(math.rad(a[1] * weight), math.rad(a[2] * weight), math.rad(a[3] * weight))
			-- Turn in the body's own directions, whichever way the joint is set up
			local frame = j:IsA("Motor6D") and j.C0.Rotation or (j.Attachment0 and j.Attachment0.CFrame.Rotation or CFrame.identity)
			out[j] = frame:Inverse() * turn * frame
		end
	end
	if weight <= 0 then
		for j in out do j.Transform = CFrame.identity end
		posed[char] = nil
	else
		posed[char] = out
	end
end
RunService.PreSimulation:Connect(function()
	-- Keep you exactly where you stood over the ball (no sinking or falling) until the swing has finished
	if stanceCF and (aimLocked or swinging) then
		local root = rootPart()
		if root then
			root.CFrame = stanceCF
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
	for char, joints in posed do
		if not char.Parent then
			posed[char] = nil
		else
			for j, t in joints do j.Transform = t end
		end
	end
end)

local playing = {} -- character -> animation being shown
animEvent.OnClientEvent:Connect(function(who, kind, name, strength)
	if who == player or not SWINGS[name] then return end
	local char = who.Character
	if char then playing[char] = {kind = kind, name = name, strength = strength, start = os.clock()} end
end)
local function play(kind, strength, extra)
	local char = player.Character
	if not char then return end
	local a = extra or {}
	a.kind, a.name, a.strength, a.start = kind, CLUBS[club].name, strength, os.clock()
	playing[char] = a
	animEvent:FireServer(kind, a.name, strength)
end

-- Stand side-on to the ball with the target on your left.
-- Your feet are level with the bottom of the ball (not the ground under you), and you're placed so the
-- club head sits just behind the ball. You may float a little if the ground under you is lower.
local HEAD_GAP = 0.15 -- studs of space between the back of the ball and the club head
local headFit = {} -- club name -> where its head sits relative to you at address (measured, not guessed)
-- Half the size of a part along a direction, however the part is turned
local function halfAlong(cf, size, axis)
	return (math.abs(cf.RightVector:Dot(axis)) * size.X + math.abs(cf.UpVector:Dot(axis)) * size.Y + math.abs(cf.LookVector:Dot(axis)) * size.Z) / 2
end
local function takeStance()
	local root = rootPart()
	local char = root and root.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local name = CLUBS[club].name
	-- While you're holding the address pose with this club, learn where its head is
	local inHand = char:FindFirstChild("GolfClub")
	local head = inHand and inHand:FindFirstChild("Head")
	if head and inHand:GetAttribute("Club") == name and not drawing and not swinging and not playing[char] then
		headFit[name] = {cf = root.CFrame:ToObjectSpace(head.CFrame), size = head.Size}
	end
	local face = aimDir:Cross(Vector3.yAxis)
	local turn = CFrame.lookAt(Vector3.zero, face)
	local hip = hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight or 2 -- R6 legs are 2 tall
	local feet = ball.Position.Y - ball.Size.Y / 2
	local rootY = feet + hip + root.Size.Y / 2
	local at
	local fit = headFit[name]
	if fit then
		local headCF = turn * fit.cf -- the head's offset from you once you're facing the ball
		local back = ball.Size.X / 2 + HEAD_GAP + halfAlong(headCF, fit.size, aimDir)
		local spot = ball.Position - aimDir * back - headCF.Position
		-- If the head would dip below the bottom of the ball, lift yourself just enough
		local sole = headCF.Position.Y - halfAlong(headCF, fit.size, Vector3.yAxis)
		rootY = math.max(rootY, feet - sole)
		at = V(spot.X, rootY, spot.Z)
	else
		-- First frame with a new club: rough spot until the head has been measured
		local spot = ball.Position - face * STAND[name]
		at = V(spot.X, rootY, spot.Z)
	end
	root.CFrame = CFrame.lookAt(at, at + face)
	root.AssemblyLinearVelocity = Vector3.zero
	stanceCF = root.CFrame
end
local function lockMovement(locked)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	-- No falling while you're over the ball, so floating a little doesn't play the fall animation
	hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, not locked)
	if locked then
		savedSpeed = savedSpeed or hum.WalkSpeed
		hum.WalkSpeed = 0
		hum.AutoRotate = false
	else
		stanceCF = nil -- let go: you drop back onto the ground
		if savedSpeed then hum.WalkSpeed = savedSpeed end
		savedSpeed = nil
		hum.AutoRotate = true
	end
end

local function setClub(i)
	club = i
	clubEvent:FireServer(CLUBS[i].name)
end
-- Pick a sensible club whenever the ball stops
local function autoClub()
	local d = distanceToPin()
	local under = workspace:Raycast(ball.Position, V(0, -3, 0), terrainOnly)
	if d < 45 or (under and under.Material == Enum.Material.Snow and d < 120) then
		setClub(#CLUBS)
		return
	end
	-- The shortest club that still gets there from this lie; driver if nothing does
	local lie = currentLie()
	local distance = lie and lie.distance or 1
	local pick = 1
	for i = #CLUBS - 1, 1, -1 do
		if CLUBS[i].carry * distance >= d * 0.95 then
			pick = i
			break
		end
	end
	setClub(pick)
end
ball:GetAttributeChangedSignal("Resting"):Connect(function()
	if ball:GetAttribute("Resting") then task.wait(0.1) autoClub() end
end)
ball:GetAttributeChangedSignal("Cup"):Connect(autoClub)
autoClub()

-- Address the ball: reach into the bag, step up beside the ball aimed at the pin, and stay there
local function startAddress()
	local cup = ball:GetAttribute("Cup")
	local toPin = cup and V(cup.X - ball.Position.X, 0, cup.Z - ball.Position.Z)
	if toPin and toPin.Magnitude > 0.1 then aimDir = toPin.Unit end
	aimLocked, drawing, addressCam = true, true, true
	lockMovement(true)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	play("Draw", 0, {
		eventAt = BAG_MOMENT,
		event = function() clubEvent:FireServer(CLUBS[club].name, true) end,
		onDone = function() drawing = false end,
	})
end
-- Step away: put the club back in the bag
local function endAim(fromAddress)
	aimLocked, drawing, charging, addressCam = false, false, false, false
	lockMovement(false)
	if not followBall then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
	play("Stow", fromAddress and 1 or 0, {
		eventAt = BAG_MOMENT,
		event = function() clubEvent:FireServer(CLUBS[club].name, false) end,
	})
end
local function startFollow(dir)
	local cam = workspace.CurrentCamera
	followBall, followStart, followRestAt = true, os.clock(), nil
	lastBallPos, lastBallDir, camDir = ball.Position, dir, dir
	cam.CameraType = Enum.CameraType.Scriptable
end
local function held(keys)
	for _, k in keys do
		if UIS:IsKeyDown(k) then return true end
	end
	return false
end

local messageId = 0
actionEvent.OnClientEvent:Connect(function(kind, value, seconds)
	if kind == "message" then
		messageId += 1
		local id = messageId
		message.Text = value
		message.Visible = true
		task.delay(type(seconds) == "number" and seconds or 3.5, function()
			if messageId == id then message.Visible = false end
		end)
	elseif kind == "face" then
		task.wait(0.3)
		local cam = workspace.CurrentCamera
		if cam.CameraType ~= Enum.CameraType.Custom then return end
		local p = ball.Position
		cam.CFrame = CFrame.lookAt(p - value * 18 + V(0, 8, 0), p + value * 40)
	end
end)

local function isSwingInput(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.F
end
UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	local key = input.KeyCode
	if isSwingInput(input) then
		if aimLocked then
			if not drawing and canSwing() then
				charging = true
				chargeStart = os.clock()
			end
		elseif canSwing() then
			startAddress()
		end
	elseif key == Enum.KeyCode.E then
		if aimLocked then
			if not charging and not swinging and not drawing then endAim(true) end
		elseif canSwing() then
			startAddress()
		end
	elseif key == Enum.KeyCode.C then
		toggleBallCam()
	elseif key == Enum.KeyCode.N then
		if ball:GetAttribute("Done") then actionEvent:FireServer("advance") end
	-- Left (Z) heads toward the putter, right (X) toward the driver
	elseif key == Enum.KeyCode.Z then
		setClub(club == #CLUBS and 1 or club + 1)
	elseif key == Enum.KeyCode.X then
		setClub(club == 1 and #CLUBS or club - 1)
	else
		local action = ({[Enum.KeyCode.T] = "goto", [Enum.KeyCode.R] = "drop", [Enum.KeyCode.LeftBracket] = "prev", [Enum.KeyCode.RightBracket] = "next"})[key]
		if action then
			if aimLocked and not swinging then endAim(true) end
			actionEvent:FireServer(action)
		end
	end
end)
UIS.InputChanged:Connect(function(input, processed)
	if not addressCam or processed then return end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		viewTarget = math.clamp(viewTarget + input.Position.Z * 0.08, 0, 1)
	elseif input.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		viewTarget = math.clamp(viewTarget + input.Delta.Y * 0.004, 0, 1)
	end
end)
UIS.InputEnded:Connect(function(input)
	if not (charging and isSwingInput(input)) then return end
	charging = false
	if not (player.Character and canSwing()) then
		endAim(true)
		return
	end
	local name, strength, dir = CLUBS[club].name, power, aimDir
	swinging = true
	takeStance()
	play("Swing", strength, {
		eventAt = impactTime(name),
		event = function()
			swingEvent:FireServer(dir, strength, name)
			-- Ball cam on: follow it until it stops. Off: straight back to your character.
			addressCam = false
			if ballCam then
				startFollow(dir)
			else
				workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			end
		end,
		onDone = function()
			swinging = false
			endAim(false)
		end,
	})
	power = 0
end)
clubButtons[1].Activated:Connect(function() setClub(club == #CLUBS and 1 or club + 1) end) -- < toward the putter
clubButtons[2].Activated:Connect(function() setClub(club == 1 and #CLUBS or club - 1) end) -- > toward the driver
player.CharacterAdded:Connect(function()
	table.clear(headFit) -- a new avatar can be a different size, so measure the club heads again
	stanceCF = nil
	swinging, drawing, charging, aimLocked, savedSpeed, followBall, addressCam = false, false, false, false, nil, false, false
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end)

local function yards(studs)
	return math.floor(studs / STUDS_PER_YARD + 0.5)
end
RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	local myChar = player.Character
	if charging then
		local t = ((os.clock() - chargeStart) / CHARGE_TIME) % 2
		power = math.max(t <= 1 and t or 2 - t, 0.02)
	end
	fill.Size = UDim2.fromScale(charging and power or 0, 1)
	fill.BackgroundColor3 = (charging and power > SWEET_SPOT) and DANGER_COLOR or POWER_COLOR

	-- Standing over the ball: only aiming left and right
	if aimLocked and not swinging then
		local turn = (held(LEFT_KEYS) and 1 or 0) - (held(RIGHT_KEYS) and 1 or 0)
		aimDir = (CFrame.Angles(0, math.rad(TURN_SPEED * turn * dt), 0) * aimDir).Unit
		takeStance()
	end
	if aimLocked and myChar and not playing[myChar] then
		applyPose(myChar, addressPose(CLUBS[club].name), 1)
	end

	-- Camera
	if followBall then
		local p = ball.Position
		local moved = (p - lastBallPos) * V(1, 0, 1)
		if moved.Magnitude > 0.05 then lastBallDir = moved.Unit end
		lastBallPos = p
		-- Stay right behind the ball the whole way; only the direction eases round on turns
		camDir = camDir:Lerp(lastBallDir, 1 - math.exp(-3 * dt))
		if camDir.Magnitude > 0.01 then camDir = camDir.Unit else camDir = lastBallDir end
		cam.CFrame = CFrame.lookAt(p - camDir * 16 + V(0, 6, 0), p + camDir * 10)
		local settled = ball:GetAttribute("Resting") or ball:GetAttribute("Done")
		if settled and os.clock() - followStart > 0.5 then
			followRestAt = followRestAt or os.clock()
		else
			followRestAt = nil
		end
		if (followRestAt and os.clock() - followRestAt > 1) or os.clock() - followStart > 40 then
			followBall = false
			if not addressCam then cam.CameraType = Enum.CameraType.Custom end
		end
	elseif addressCam then
		-- W/S, the arrow keys, the scroll wheel or right-drag up and down raise the view toward top-down
		viewTarget = math.clamp(viewTarget + ((held(UP_KEYS) and 1 or 0) - (held(DOWN_KEYS) and 1 or 0)) * VIEW_SPEED * dt, 0, 1)
		viewHeight += (viewTarget - viewHeight) * (1 - math.exp(-8 * dt))
		-- Swing the camera up over you and the ball: low and behind at 0, nearly overhead at 1
		local p, t = ball.Position, viewHeight
		local root = rootPart()
		local focus = (root and p:Lerp(root.Position, 0.5) or p) + V(0, 2, 0)
		local pitch = math.rad(15 + 65 * t)
		local dist = 18 + 10 * t
		local eye = focus - aimDir * (math.cos(pitch) * dist) + V(0, math.sin(pitch) * dist, 0)
		cam.CFrame = CFrame.lookAt(eye, (p + aimDir * 40):Lerp(focus + aimDir * 2, t))
	else
		local look = cam.CFrame.LookVector
		local flat = V(look.X, 0, look.Z)
		if flat.Magnitude > 0.01 then aimDir = flat.Unit end
	end

	showWind(aimLocked)

	-- Every animation being shown
	local after = {}
	for char, a in playing do
		if not char.Parent then
			playing[char] = nil
			if a.onDone then table.insert(after, a.onDone) end
			continue
		end
		local t = os.clock() - a.start
		local pose, weight, finished = clipPose(a, t)
		applyPose(char, pose, weight)
		if a.event and t >= a.eventAt then
			table.insert(after, a.event)
			a.event = nil
		end
		if finished then
			-- Other players keep standing over the ball after drawing a club
			playing[char] = (a.kind == "Draw" and char ~= myChar) and {kind = "Hold", name = a.name, strength = 0, start = os.clock()} or nil
			if a.event then table.insert(after, a.event) end
			if a.onDone then table.insert(after, a.onDone) end
		end
	end
	for _, f in after do f() end

	local c = CLUBS[club]
	local lie = currentLie()
	local reach = c.carry and c.carry * (lie and lie.distance or 1) or c.roll
	local ready = canSwing()
	if ready then
		-- Full distance at the white line; the red part adds a little more (same rule as the server)
		local shot = not charging and 1 or power > SWEET_SPOT and 1 + (power - SWEET_SPOT) / (1 - SWEET_SPOT) * OVERSWING_BONUS or power / SWEET_SPOT
		local dist = reach * shot
		local p = ball.Position
		local mid = p + aimDir * 5.5 - V(0, 0.4, 0)
		aimLine.CFrame = CFrame.lookAt(mid, mid + aimDir)
		local target = p + aimDir * dist
		local g = workspace:Raycast(target + V(0, 500, 0), V(0, -1000, 0), terrainOnly)
		local size = math.clamp(dist * 0.035, 2, 14)
		ring.Size = V(0.15, size, size)
		ring.CFrame = CFrame.new(target.X, (g and g.Position.Y or p.Y) + 0.2, target.Z) * CFrame.Angles(0, 0, math.rad(90))
		aimLine.Parent, ring.Parent = cam, cam
	else
		aimLine.Parent, ring.Parent = nil, nil
	end

	local score = player:GetAttribute("GolfScore") or 0
	line1.Text = string.format("HOLE %d   PAR %d   %d YDS", player:GetAttribute("GolfHole") or 1, player:GetAttribute("GolfPar") or 4, player:GetAttribute("GolfYards") or 0)
	line2.Text = string.format("Stroke %d   |   Score %s   |   %d yds to pin", player:GetAttribute("GolfStrokes") or 0, score == 0 and "E" or score > 0 and "+" .. score or tostring(score), yards(distanceToPin()))
	if lie and c.carry then
		clubLabel.Text = string.format("%s  up to %d yds  |  %s -%d%%", c.name, yards(reach), lie.name, math.floor((1 - lie.distance) * 100 + 0.5))
	else
		clubLabel.Text = string.format("%s  (%s, up to %d yds)", c.name, c.short, yards(reach))
	end
	local done = ball:GetAttribute("Done")
	nextButton.Visible = done == true
	if done then
		local hole = player:GetAttribute("GolfHole") or 1
		nextButton.Text = hole == 9 and "  New round: Hole 1  (N)  " or string.format("  Go to Hole %d  (N)  ", hole + 1)
	end
	if done then
		hint.Text = "Holed! Look around, then press N or the green button for the next hole."
	elseif not ball:GetAttribute("Resting") then
		hint.Text = "Ball's moving..."
	elseif charging then
		hint.Text = power > SWEET_SPOT and "Too hard! In the red the ball goes left or right." or "Let go before the white line for a straight shot.\nA / D still aims."
	elseif drawing then
		hint.Text = "Grabbing a club..."
	elseif aimLocked then
		hint.Text = "A / D to aim. W / S (or scroll) to look higher or lower.\nHold click to charge, let go to swing. E to step away."
	elseif ready then
		hint.Text = "Press E or click to address the ball.\nZ / X club   T go to ball   R replay (+1)   C ball cam   [ ] hole"
	else
		hint.Text = "Press T to go to your ball (the glowing one)"
	end
end)
]==]
client.Parent = SPS

print("Golf ready (version: signs v2): press Play, then T to go to your ball")
