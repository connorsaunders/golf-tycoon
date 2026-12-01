-- Golf shop attendant, golfers and money (no upgrade buttons).
-- Paste into the Studio Command Bar while the game is stopped. Run after the hills, pro shop and parking lot scripts.
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material

local base = workspace:FindFirstChild("ProShopBase")
local foundation = base and base:FindFirstChild("Foundation")
local oldShop = workspace:FindFirstChild("ProShop_Old")
assert(foundation and oldShop, "Run the pro shop script first")
assert(workspace:FindFirstChild("CarPark"), "Run the parking lot script first")

for _, spot in {{RS, "GolfGame"}, {SSS, "GolfTycoon"}, {SPS, "GolfersClient"}, {workspace, "GolfShopAttendant"}, {workspace, "UpgradePad"}, {workspace, "BallMachine"}} do
	local item = spot[1]:FindFirstChild(spot[2])
	if item then item:Destroy() end
end
-- Only one money script can run
for _, s in SSS:GetChildren() do
	if s:IsA("Script") and s.Source:find("STARTING_CASH", 1, true) then s.Enabled = false end
end
-- The fallen beam blocks the way to the counter
local beam = oldShop:FindFirstChild("FallenBeam", true)
if beam then beam:Destroy() end

local floorPart = oldShop:FindFirstChild("Floor", true)
local floorY = foundation.Position.Y + foundation.Size.Y / 2 + (floorPart and floorPart.Size.Y or 0.4)
local site = CFrame.new(44.5, floorY, 78.4) * CFrame.Angles(0, math.rad(-73.7), 0)

-- Attendant behind the counter
local npc = Instance.new("Model")
npc.Name = "GolfShopAttendant"
local stand = site * CFrame.new(23, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
local function add(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
-- The counter was scaled up with the shop, so bring it down to waist height in both versions
local unlocks = game:GetService("ServerStorage"):FindFirstChild("Unlocks")
for _, shop in {oldShop, unlocks and unlocks:FindFirstChild("ProShop") or oldShop} do
	local counter = shop:FindFirstChild("Counter", true)
	if counter then
		counter.Size = V(counter.Size.X, 3.4, counter.Size.Z)
		counter.CFrame = counter.CFrame + V(0, floorY + 1.7 - counter.Position.Y, 0)
	end
end
add(npc, "Step", V(4, 0.6, 5), stand * CFrame.new(0, 0.3, 0), rgb(95, 72, 52), M.WoodPlanks)
local feet = stand * CFrame.new(0, 0.6, 0)
for _, x in {-0.5, 0.5} do
	add(npc, "Leg", V(0.9, 2, 0.9), feet * CFrame.new(x, 1, 0), rgb(60, 62, 70))
end
add(npc, "Torso", V(2, 2, 1), feet * CFrame.new(0, 3, 0), rgb(35, 95, 60))
for _, x in {-1.4, 1.4} do
	add(npc, "Arm", V(0.8, 2, 0.8), feet * CFrame.new(x, 3.2, -0.4) * CFrame.Angles(math.rad(35), 0, 0), rgb(225, 185, 150))
end
local head = add(npc, "Head", V(1.3, 1.3, 1.3), feet * CFrame.new(0, 4.7, 0), rgb(225, 185, 150), M.SmoothPlastic, Enum.PartType.Ball)
add(npc, "Cap", V(1.4, 0.45, 1.4), feet * CFrame.new(0, 5.25, 0), rgb(245, 245, 240))
add(npc, "Brim", V(1.2, 0.15, 0.8), feet * CFrame.new(0, 5.1, -0.9), rgb(245, 245, 240))
for _, x in {-0.25, 0.25} do
	add(npc, "Eye", V(0.18, 0.22, 0.1), feet * CFrame.new(x, 4.8, -0.64), rgb(25, 25, 25))
end
local tag = Instance.new("BillboardGui")
tag.Name = "NameTag"
tag.Size = UDim2.fromScale(8, 1.4)
tag.StudsOffset = V(0, 2, 0)
tag.MaxDistance = 80
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "Golf Shop Attendant"
label.TextScaled = true
label.TextColor3 = rgb(255, 255, 255)
label.TextStrokeTransparency = 0.3
label.Parent = tag
tag.Parent = head
npc.Parent = workspace

-- Range ball machine
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = {workspace.Terrain}
local hit = workspace:Raycast(V(5, 300, 121), V(0, -700, 0), rayParams)
assert(hit, "Run the hills script first")
local machine = Instance.new("Model")
machine.Name = "BallMachine"
local spot = CFrame.new(4, hit.Position.Y, 121) * CFrame.Angles(0, math.rad(-90), 0) -- front faces the golfers
add(machine, "Slab", V(8, 3, 8), spot * CFrame.new(0, -1.4, -2), rgb(125, 118, 105), M.Concrete).CanCollide = true
local body = add(machine, "Body", V(4, 6.5, 3.5), spot * CFrame.new(0, 3.35, 0), rgb(40, 90, 60), M.Metal)
body.CanCollide = true
add(machine, "Top", V(4.3, 0.4, 3.8), spot * CFrame.new(0, 6.8, 0), rgb(60, 62, 65), M.Metal)
add(machine, "Window", V(2.8, 1.4, 0.15), spot * CFrame.new(0, 4.2, -1.78), rgb(225, 225, 220), M.Glass)
add(machine, "Chute", V(1.4, 0.4, 1.2), spot * CFrame.new(0, 2.5, -2.2) * CFrame.Angles(math.rad(-20), 0, 0), rgb(150, 150, 155), M.Metal)
add(machine, "Button", V(0.4, 0.4, 0.2), spot * CFrame.new(1.5, 3, -1.8), rgb(90, 255, 110), M.Neon)
add(machine, "Rack", V(2, 0.2, 1.4), spot * CFrame.new(3.4, 1.2, -0.4), rgb(70, 70, 74), M.Metal)
for k = 0, 2 do
	add(machine, "Bucket", V(1, 1.1, 1), spot * CFrame.new(3.4, 1.85 + k * 0.6, -0.4), rgb(230, 190, 60), M.SmoothPlastic)
end
local machineSign = add(machine, "Sign", V(3.8, 1.1, 0.2), spot * CFrame.new(0, 5.7, -1.8), rgb(25, 60, 40), M.SmoothPlastic)
local signGui = Instance.new("SurfaceGui")
signGui.Face = Enum.NormalId.Front
signGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
signGui.Parent = machineSign
local signText = label:Clone()
signText.Text = "RANGE BALLS"
signText.Parent = signGui
machine.Parent = workspace

-- Match the car traffic to the course rating, and start with two parked cars
local carScript = SPS:FindFirstChild("ArrivingCars")
if carScript and not carScript.Source:find("CourseRating", 1, true) then
	local from, to = carScript.Source:find("\t\tif cf then", 1, true)
	if from then
		carScript.Source = carScript.Source:sub(1, from - 1) .. '\t\tif cf and i <= (workspace:GetAttribute("CourseRating") or 1) then' .. carScript.Source:sub(to + 1)
	else
		warn("Could not reduce the car traffic")
	end
end
local kept = 0
for _, car in workspace.CarPark:GetChildren() do
	if car.Name == "ParkedCar" then
		kept += 1
		if kept > 2 then car:Destroy() end
	end
end

-- Shared game folder
local game_ = Instance.new("Folder")
game_.Name = "GolfGame"
local active = Instance.new("Folder")
active.Name = "Active"
active.Parent = game_

local routes = Instance.new("ModuleScript")
routes.Name = "Routes"
routes.Source = [==[
-- Builds one golfer's whole visit. The same kind and seed always gives the same visit.
local Routes = {}
local SPEED = 14

local lot = CFrame.fromMatrix(Vector3.new(70, 0, 35), Vector3.new(0.9718, 0, -0.2361), Vector3.new(0, 1, 0), Vector3.new(0.2361, 0, 0.9718))
local site = CFrame.new(44.5, 0, 78.4) * CFrame.Angles(0, math.rad(-73.7), 0)
local function L(u, v) local p = (lot * CFrame.new(u, 0, v)).Position return {p.X, p.Z} end
local function S(x, z) local p = (site * CFrame.new(x, 0, z)).Position return {p.X, p.Z} end

local HOLES = {
	{{255, 131}, {483, 553}},
	{{500, 604}, {309, 697}},
	{{270, 760}, {161, 888}},
	{{175, 761}, {408, 521}},
	{{266, 559}, {-52, 855}, {-158, 815}, {-259, 747}},
	{{-307, 684}, {-79, 692}},
	{{23, 622}, {-105, 384}},
	{{-196, 233}, {-266, 27}},
	{{-347, -73}, {-100, -132}, {-9, -139}, {132, -43}},
}
local ARRIVE = {L(90, 50), L(6, 50), L(5, 10), L(-13, -3), S(-37, 0)}
local COUNTER = S(11, 0)
local BEHIND_COUNTER = S(23, 0)
local OUT = {S(-26, 2), S(-38, 3)}
local TO_MACHINE = {S(-38, 33), S(30, 36), {10, 121}}
local MACHINE = {4, 121}
local FROM_RANGE = {{10, 139}, S(30, 36), S(-38, 33), S(-38, 3)}
local TO_FIRST = {L(-13, -3), L(5, 10), L(5, 63), L(116, 63)}
local TO_NINTH = {{22, 14}, {-52, 38}, {-78, 44}, {-140, 20}, {-204, 3}, {-270, -34}, {-329, -50}}
local HOME = {L(90, -8), L(32, -5), L(28, 6), L(12, 30), L(6, 50), L(90, 50)}
local SHOP_TO_LOT = {L(-13, -3), L(5, 10), L(6, 50), L(90, 50)}

function Routes.build(kind, seed)
	local rng = Random.new(seed)
	local segments, t, at = {}, 0, ARRIVE[1]
	local ball, payTime, bucket = nil, 0, nil

	local function walk(p)
		local d = math.sqrt((p[1] - at[1]) ^ 2 + (p[2] - at[2]) ^ 2)
		if d > 0.05 then
			table.insert(segments, {action = "walk", t0 = t, t1 = t + d / SPEED, a = at, b = p, ball = ball, bucket = bucket})
			t = t + d / SPEED
			at = p
		end
	end
	local function walkAll(list)
		for _, p in list do walk(p) end
	end
	local function wait(action, seconds, look, ballTo)
		table.insert(segments, {action = action, t0 = t, t1 = t + seconds, a = at, b = at, look = look, ballTo = ballTo, ball = ball, bucket = bucket})
		t = t + seconds
		ball = ballTo
	end

	walkAll(ARRIVE)
	walk(COUNTER)
	payTime = t + 1.5
	wait("pay", 3, BEHIND_COUNTER)
	walkAll(OUT)

	local function playHole(h)
		local points = h
		local side = rng:NextNumber(-3, 3)
		walk({points[1][1] + side, points[1][2]})
		for i = 2, #points do
			local goal = points[i]
			local last = i == #points
			local d = math.sqrt((goal[1] - at[1]) ^ 2 + (goal[2] - at[2]) ^ 2)
			local shots = math.max(1, math.ceil(d / 190))
			local from = at
			for s = 1, shots do
				local f = s / shots
				local spread = last and s == shots and 5 or 9
				local to = {
					from[1] + (goal[1] - from[1]) * f + rng:NextNumber(-spread, spread),
					from[2] + (goal[2] - from[2]) * f + rng:NextNumber(-spread, spread),
				}
				wait("swing", 4, to, to)
				walk(to)
			end
		end
		wait("putt", 3, points[#points], points[#points])
		walk(points[#points])
		ball = nil
		wait("idle", 1, {at[1] + 1, at[2]}, nil)
	end

	if kind == "range" then
		walkAll(TO_MACHINE)
		bucket = "fill"
		wait("machine", 6, MACHINE)
		bucket = "carry"
		walk({10, 139})
		local bay = rng:NextInteger(0, 7) / 7
		walk({-4 + 96 * bay, 146 - 34 * bay})
		bucket = "ground"
		for _ = 1, rng:NextInteger(10, 16) do
			local target = {at[1] + rng:NextNumber(30, 90), at[2] + rng:NextNumber(110, 260)}
			wait("swing", 4, target, target)
			ball = nil
		end
		bucket = nil
		walkAll(FROM_RANGE)
		walkAll(SHOP_TO_LOT)
	else
		if kind == "full" then
			walkAll(TO_FIRST)
			for _, h in HOLES do playHole(h) end
		else
			walkAll(TO_NINTH)
			playHole(HOLES[9])
		end
		walkAll(HOME)
	end
	return {segments = segments, payTime = payTime, total = t, bob = rng:NextNumber(0, 6)}
end

return Routes
]==]
routes.Parent = game_
game_.Parent = RS

local server = Instance.new("Script")
server.Name = "GolfTycoon"
server.Source = [==[
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local folder = RS:WaitForChild("GolfGame")
local active = folder:WaitForChild("Active")
local Routes = require(folder:WaitForChild("Routes"))

-- Easy numbers to change
local START_CASH = 0
local COURSE_RATING = 1 -- 1 (run down) to 7 (world class)
local FEE_BASE, FEE_PER_STAR = 5, 5
local RANGE_SHARE = 0.5 -- range golfers pay half price
local RANGE_CHANCE = 0.4 -- how many golfers come for the range
local SECONDS_BETWEEN = {60, 42, 30, 21, 14, 9, 5} -- one per star
local FULL_ROUND_CHANCE = 0.25 -- play all nine; everyone else plays only hole 9
local ALREADY_PLAYING = 1 -- golfers here when the server starts
local BUSY, MAX_GOLFERS = 28, 50

-- Anything that improves the course later only has to raise this attribute
local rating, fee, gap
local function readRating()
	local value = workspace:GetAttribute("CourseRating")
	rating = math.clamp(math.floor(type(value) == "number" and value == value and value or 1), 1, #SECONDS_BETWEEN)
	fee = FEE_BASE + FEE_PER_STAR * rating
	gap = SECONDS_BETWEEN[rating]
	workspace:SetAttribute("GreenFee", fee)
	workspace:SetAttribute("GolferEvery", gap)
end
workspace:SetAttribute("CourseRating", COURSE_RATING)
readRating()
workspace:GetAttributeChangedSignal("CourseRating"):Connect(readRating)

-- Money
local function setupPlayer(player)
	if player:FindFirstChild("leaderstats") then return end
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = START_CASH
	cash.Parent = stats
	stats.Parent = player
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do setupPlayer(player) end
local function payEveryone(amount)
	for _, player in Players:GetPlayers() do
		local stats = player:FindFirstChild("leaderstats")
		local cash = stats and stats:FindFirstChild("Cash")
		if cash then cash.Value += amount end
	end
end

-- Golfers
local rng = Random.new()
local function sendGolfer(alreadyHere)
	local roll = rng:NextNumber()
	local kind = roll < RANGE_CHANCE and "range" or roll < RANGE_CHANCE + FULL_ROUND_CHANCE and "full" or "nine"
	-- When it gets busy, new golfers play a short round so nobody is turned away
	if not alreadyHere and #active:GetChildren() >= BUSY and kind == "full" then kind = "nine" end
	local seed = rng:NextInteger(1, 1000000)
	local visit = Routes.build(kind, seed)
	local elapsed = 0
	if alreadyHere then
		-- Part way through a round, and already paid
		elapsed = rng:NextNumber(visit.payTime + 5, visit.total * 0.9)
	end
	local golfer = Instance.new("Configuration")
	golfer.Name = "Golfer"
	golfer:SetAttribute("Kind", kind)
	golfer:SetAttribute("Seed", seed)
	golfer:SetAttribute("Start", workspace:GetServerTimeNow() - elapsed)
	golfer.Parent = active
	if not alreadyHere then
		task.delay(visit.payTime, function()
			local paid = kind == "range" and math.ceil(fee * RANGE_SHARE) or fee
			golfer:SetAttribute("Paid", paid)
			payEveryone(paid)
		end)
	end
	task.delay(visit.total - elapsed, function()
		golfer:Destroy()
	end)
end

for _ = 1, ALREADY_PLAYING do sendGolfer(true) end
while true do
	if #active:GetChildren() < MAX_GOLFERS then sendGolfer(false) end
	task.wait(gap)
end
]==]
server.Parent = SSS

local client = Instance.new("LocalScript")
client.Name = "GolfersClient"
client.Source = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local folder = RS:WaitForChild("GolfGame")
local active = folder:WaitForChild("Active")
local Routes = require(folder:WaitForChild("Routes"))
local player = Players.LocalPlayer

local SKIN = {Color3.fromRGB(240, 205, 170), Color3.fromRGB(205, 160, 120), Color3.fromRGB(150, 105, 75), Color3.fromRGB(95, 65, 48)}
local SHIRT = {Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 110, 190), Color3.fromRGB(245, 245, 240), Color3.fromRGB(240, 190, 70), Color3.fromRGB(120, 70, 150), Color3.fromRGB(240, 140, 170)}
local PANTS = {Color3.fromRGB(70, 72, 80), Color3.fromRGB(200, 185, 150), Color3.fromRGB(40, 50, 75), Color3.fromRGB(235, 235, 230)}

-- Surfaces golfers can stand on
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
local function refreshGround()
	local list = {workspace.Terrain}
	local base = workspace:FindFirstChild("ProShopBase")
	if base then table.insert(list, base) end
	for _, name in {"ProShop_Old", "ProShop"} do
		local shop = workspace:FindFirstChild(name)
		local floor = shop and shop:FindFirstChild("Floor", true)
		if floor then table.insert(list, floor) end
	end
	local lot = workspace:FindFirstChild("CarPark")
	if lot then
		for _, p in lot:GetChildren() do
			if p.Name == "Asphalt" or p.Name == "DriveRamp" or p.Name == "Walkway" then table.insert(list, p) end
		end
	end
	local map = workspace:FindFirstChild("ValleyMap")
	if map then
		for _, name in {"Bridges", "Plaza"} do
			local m = map:FindFirstChild(name)
			if m then table.insert(list, m) end
		end
	end
	params.FilterDescendantsInstances = list
end
refreshGround()
task.spawn(function()
	while task.wait(5) do refreshGround() end
end)
local function ground(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -700, 0), params)
	return hit and hit.Position.Y
end

local holder = Instance.new("Folder")
holder.Name = "GolferModels"
holder.Parent = workspace

local function part(size, color, shape)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Shape = shape or Enum.PartType.Block
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = holder
	return p
end

local golfers = {}
local function addGolfer(config)
	if golfers[config] then return end
	local seed = config:GetAttribute("Seed")
	local kind = config:GetAttribute("Kind")
	local start = config:GetAttribute("Start")
	if not (seed and kind and start) then return end
	local rng = Random.new(seed + 7)
	local skin, shirt, pants = SKIN[rng:NextInteger(1, #SKIN)], SHIRT[rng:NextInteger(1, #SHIRT)], PANTS[rng:NextInteger(1, #PANTS)]
	local g = {config = config, visit = Routes.build(kind, seed), start = start, index = 1}
	g.torso = part(Vector3.new(2, 2, 1), shirt)
	g.head = part(Vector3.new(1.3, 1.3, 1.3), skin, Enum.PartType.Ball)
	g.cap = part(Vector3.new(1.4, 0.4, 1.4), SHIRT[rng:NextInteger(1, #SHIRT)])
	g.legL = part(Vector3.new(0.9, 2, 0.9), pants)
	g.legR = part(Vector3.new(0.9, 2, 0.9), pants)
	g.armL = part(Vector3.new(0.7, 2, 0.7), skin)
	g.armR = part(Vector3.new(0.7, 2, 0.7), skin)
	g.club = part(Vector3.new(0.15, 3.4, 0.15), Color3.fromRGB(190, 190, 195))
	g.clubHead = part(Vector3.new(0.8, 0.35, 0.4), Color3.fromRGB(60, 60, 65))
	g.ball = part(Vector3.new(0.5, 0.5, 0.5), Color3.new(1, 1, 1), Enum.PartType.Ball)
	g.bucket = part(Vector3.new(1, 1.1, 1), Color3.fromRGB(230, 190, 60))
	g.fill = part(Vector3.new(0.85, 0.25, 0.85), Color3.new(1, 1, 1))
	g.list = {g.bucket, g.fill, g.torso, g.head, g.cap, g.legL, g.legR, g.armL, g.armR, g.club, g.clubHead}
	golfers[config] = g

	local function showPayment()
		local amount = config:GetAttribute("Paid")
		local npc = workspace:FindFirstChild("GolfShopAttendant")
		local head = npc and npc:FindFirstChild("Head")
		if not amount or not head then return end
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(5, 2)
		gui.StudsOffset = Vector3.new(0, 3, 0)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 150
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Text = "+$" .. amount
		text.TextScaled = true
		text.Font = Enum.Font.GothamBold
		text.TextColor3 = Color3.fromRGB(110, 255, 120)
		text.TextStrokeTransparency = 0.2
		text.Parent = gui
		gui.Parent = head
		TweenService:Create(gui, TweenInfo.new(1.8), {StudsOffset = Vector3.new(0, 8, 0)}):Play()
		task.delay(1.8, function() gui:Destroy() end)
	end
	config:GetAttributeChangedSignal("Paid"):Connect(showPayment)
end
local function removeGolfer(config)
	local g = golfers[config]
	if not g then return end
	golfers[config] = nil
	for _, p in g.list do p:Destroy() end
	g.ball:Destroy()
end
active.ChildAdded:Connect(function(c)
	task.defer(addGolfer, c)
end)
active.ChildRemoved:Connect(removeGolfer)
for _, c in active:GetChildren() do addGolfer(c) end

local FAR = CFrame.new(0, -400, 0)
local function hide(g)
	for _, p in g.list do p.CFrame = FAR end
	g.ball.CFrame = FAR
end
local function limb(root, x, hipY, angle)
	return root * CFrame.new(x, hipY, 0) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, -1, 0)
end

local function update(g, now, focus)
	local t = now - g.start
	local segments = g.visit.segments
	while g.index < #segments and t > segments[g.index].t1 do g.index += 1 end
	local s = segments[g.index]
	if t < 0 or t > g.visit.total then hide(g) return end

	local f = math.clamp((t - s.t0) / math.max(s.t1 - s.t0, 0.001), 0, 1)
	local x, z = s.a[1] + (s.b[1] - s.a[1]) * f, s.a[2] + (s.b[2] - s.a[2]) * f
	if (Vector3.new(x, focus.Y, z) - focus).Magnitude > 700 then hide(g) return end
	local y = ground(x, z)
	if not y then hide(g) return end

	local toward = s.action == "walk" and s.b or s.look
	local dir = toward and Vector3.new(toward[1] - x, 0, toward[2] - z) or Vector3.zero
	if s.action == "walk" then dir = Vector3.new(s.b[1] - s.a[1], 0, s.b[2] - s.a[2]) end
	if dir.Magnitude > 0.01 then g.dir = dir.Unit end
	local facing = g.dir or Vector3.new(0, 0, -1)
	local golfing = s.action == "swing" or s.action == "putt"
	local pos = Vector3.new(x, y, z)
	if golfing then
		-- Stand side-on to the target
		facing = Vector3.new(-facing.Z, 0, facing.X)
	end
	local root = CFrame.lookAt(pos, pos + facing)

	local leg, arm, lean = 0, 0, 0
	if s.action == "walk" then
		leg = math.sin(t * 9 + g.visit.bob) * 0.6
		arm = -leg
	elseif s.action == "pay" or s.action == "machine" then
		arm = 1.3
	end
	local e = t - s.t0
	local twist = 0
	if golfing then
		lean = -0.15
		arm = 0.6
		if s.action == "swing" then
			if e < 1.2 then
				twist = 0
			elseif e < 1.9 then
				twist = (e - 1.2) / 0.7 * 1.9
			elseif e < 2.1 then
				twist = 1.9 - (e - 1.9) / 0.2 * 1.9
			elseif e < 2.4 then
				twist = -(e - 2.1) / 0.3 * 1.9
			else
				twist = -1.9 * math.clamp(1 - (e - 3) / 0.8, 0, 1)
			end
		elseif e > 0.8 and e < 1.4 then
			twist = math.sin((e - 0.8) / 0.6 * math.pi * 2) * 0.35
		end
	end

	local upper = root * CFrame.new(0, 2, 0) * CFrame.Angles(lean, twist * 0.35, 0) * CFrame.new(0, -2, 0)
	g.legL.CFrame = limb(root, -0.5, 2, leg)
	g.legR.CFrame = limb(root, 0.5, 2, -leg)
	g.torso.CFrame = upper * CFrame.new(0, 3, 0)
	g.head.CFrame = upper * CFrame.new(0, 4.7, 0)
	g.cap.CFrame = upper * CFrame.new(0, 5.2, 0)
	if golfing then
		local shoulders = upper * CFrame.new(0, 3.8, -0.3) * CFrame.Angles(0, 0, twist)
		g.armL.CFrame = shoulders * CFrame.new(-0.5, 0, 0) * CFrame.Angles(arm, 0, 0.35) * CFrame.new(0, -1, 0)
		g.armR.CFrame = shoulders * CFrame.new(0.5, 0, 0) * CFrame.Angles(arm, 0, -0.35) * CFrame.new(0, -1, 0)
		local grip = shoulders * CFrame.Angles(arm, 0, 0) * CFrame.new(0, -1.8, 0)
		g.club.CFrame = grip * CFrame.new(0, -1.5, 0)
		g.clubHead.CFrame = grip * CFrame.new(0, -3.1, 0)
	else
		g.armL.CFrame = limb(upper, -1.35, 4, arm)
		g.armR.CFrame = limb(upper, 1.35, 4, s.action == "pay" and 0.2 or -arm)
		g.club.CFrame = upper * CFrame.new(1.1, 3.2, 0.75) * CFrame.Angles(0, 0, 0.25)
		g.clubHead.CFrame = upper * CFrame.new(0.7, 4.9, 0.75)
	end

	-- Range bucket
	local bucketCF = FAR
	if s.bucket == "fill" then
		bucketCF = root * CFrame.new(0, 0.6, -3.1)
	elseif s.bucket == "carry" then
		bucketCF = g.armL.CFrame * CFrame.new(0, -1.5, 0)
	elseif s.bucket == "ground" then
		bucketCF = root * CFrame.new(2.2, 0.6, -2.4)
	end
	g.bucket.CFrame = bucketCF
	g.fill.CFrame = (s.bucket == nil or (s.bucket == "fill" and e < 3)) and FAR or bucketCF * CFrame.new(0, 0.55, 0)

	-- Ball
	local ballCF = FAR
	if s.action == "machine" and e > 1.4 and e < 4.6 then
		-- Balls drop from the chute into the bucket
		local drop = (e * 4) % 1
		ballCF = root * CFrame.new(0, 2.4 - drop * 1.6, -3.4 + drop * 0.3)
	end
	if golfing and s.ballTo then
		local from = pos + facing * 2.9
		local gy = ground(from.X, from.Z) or y
		local hitAt, flight = s.action == "swing" and 2.05 or 1.2, s.action == "swing" and 1.7 or 1.2
		local p = math.clamp((e - hitAt) / flight, 0, 1)
		local ty = ground(s.ballTo[1], s.ballTo[2]) or y
		local start, finish = Vector3.new(from.X, gy + 0.25, from.Z), Vector3.new(s.ballTo[1], ty + 0.25, s.ballTo[2])
		local arc = s.action == "swing" and math.sin(p * math.pi) * (finish - start).Magnitude * 0.22 or 0
		ballCF = CFrame.new(start:Lerp(finish, p) + Vector3.new(0, arc, 0))
	elseif s.ball then
		local by = ground(s.ball[1], s.ball[2])
		if by then ballCF = CFrame.new(s.ball[1], by + 0.25, s.ball[2]) end
	end
	g.ball.CFrame = ballCF
end

-- Small display
local gui = Instance.new("ScreenGui")
gui.Name = "CourseInfo"
gui.ResetOnSpawn = false
local info = Instance.new("TextLabel")
info.AnchorPoint = Vector2.new(0.5, 0)
info.Position = UDim2.new(0.5, 0, 0, 8)
info.Size = UDim2.new(0, 420, 0, 34)
info.BackgroundColor3 = Color3.fromRGB(20, 45, 30)
info.BackgroundTransparency = 0.25
info.TextColor3 = Color3.new(1, 1, 1)
info.TextScaled = true
info.Font = Enum.Font.GothamBold
info.Parent = gui
local corner = Instance.new("UICorner")
corner.Parent = info
gui.Parent = player:WaitForChild("PlayerGui")
task.spawn(function()
	while true do
		local rating = workspace:GetAttribute("CourseRating") or 1
		info.Text = string.format("  Course rating %d/7   |   Golfers %d   |   $%d a round  ", rating, #active:GetChildren(), workspace:GetAttribute("GreenFee") or 0)
		task.wait(0.5)
	end
end)

RunService.RenderStepped:Connect(function()
	local now = workspace:GetServerTimeNow()
	local camera = workspace.CurrentCamera
	local focus = camera and camera.CFrame.Position or Vector3.zero
	for _, g in golfers do update(g, now, focus) end
end)
]==]
client.Parent = SPS

print("Attendant, golfers and money ready")
