-- Golf shop attendant, golfers, money and course upgrades.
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

for _, spot in {{RS, "GolfGame"}, {SSS, "GolfTycoon"}, {SPS, "GolfersClient"}, {workspace, "GolfShopAttendant"}, {workspace, "UpgradePad"}} do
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

-- One pad near the spawn always sells the next upgrade
local pad = Instance.new("Part")
pad.Name = "UpgradePad"
pad.Size = V(8, 0.5, 8)
pad.Position = V(0, 0.25, -16)
pad.Anchored = true
pad.Color = rgb(80, 200, 100)
pad.Material = M.Neon
local padGui = Instance.new("BillboardGui")
padGui.Name = "Price"
padGui.Size = UDim2.fromScale(14, 4)
padGui.StudsOffset = V(0, 5, 0)
padGui.MaxDistance = 150
local padLabel = label:Clone()
padLabel.Text = ""
padLabel.Parent = padGui
padGui.Parent = pad
pad.Parent = workspace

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
local TO_RANGE = {S(-38, 33), S(30, 36), {10, 139}}
local FROM_RANGE = {{10, 139}, S(30, 36), S(-38, 33), S(-38, 3)}
local TO_FIRST = {L(-13, -3), L(5, 10), L(5, 63), L(116, 63)}
local TO_NINTH = {{22, 14}, {-52, 38}, {-78, 44}, {-140, 20}, {-204, 3}, {-270, -34}, {-329, -50}}
local HOME = {L(90, -8), L(32, -5), L(28, 6), L(12, 30), L(6, 50), L(90, 50)}
local SHOP_TO_LOT = {L(-13, -3), L(5, 10), L(6, 50), L(90, 50)}

function Routes.build(kind, seed)
	local rng = Random.new(seed)
	local segments, t, at = {}, 0, ARRIVE[1]
	local ball, payTime = nil, 0

	local function walk(p)
		local d = math.sqrt((p[1] - at[1]) ^ 2 + (p[2] - at[2]) ^ 2)
		if d > 0.05 then
			table.insert(segments, {action = "walk", t0 = t, t1 = t + d / SPEED, a = at, b = p, ball = ball})
			t = t + d / SPEED
			at = p
		end
	end
	local function walkAll(list)
		for _, p in list do walk(p) end
	end
	local function wait(action, seconds, look, ballTo)
		table.insert(segments, {action = action, t0 = t, t1 = t + seconds, a = at, b = at, look = look, ballTo = ballTo, ball = ball})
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
		walkAll(TO_RANGE)
		local bay = rng:NextInteger(0, 7) / 7
		walk({-4 + 96 * bay, 146 - 34 * bay})
		for _ = 1, rng:NextInteger(6, 10) do
			local far = rng:NextNumber(110, 260)
			wait("swing", 4, {at[1] + rng:NextNumber(0, 60), at[2] + far}, {at[1] + rng:NextNumber(0, 60), at[2] + far})
			ball = nil
		end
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
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local Terrain = workspace.Terrain
local folder = RS:WaitForChild("GolfGame")
local active = folder:WaitForChild("Active")
local Routes = require(folder:WaitForChild("Routes"))
local pad = workspace:WaitForChild("UpgradePad")

-- Easy numbers to change
local START_CASH = 50
local FEE_BASE, FEE_PER_STAR = 10, 5
local SECONDS_BETWEEN = {14, 11, 9, 7, 6, 5, 4} -- one per star
local MAX_GOLFERS = 45

local rating = 1
local function fee()
	return FEE_BASE + FEE_PER_STAR * rating
end
local function publish()
	workspace:SetAttribute("CourseRating", rating)
	workspace:SetAttribute("GreenFee", fee())
	workspace:SetAttribute("GolferEvery", SECONDS_BETWEEN[rating])
end

local function color(material, r, g, b)
	Terrain:SetMaterialColor(material, Color3.fromRGB(r, g, b))
end
local UPGRADES = {
	{"Clear the weeds", 100, function()
		for _, name in {"ValleyMap", "ProShop_Old"} do
			local model = workspace:FindFirstChild(name)
			if model then
				for _, p in model:GetDescendants() do
					if p.Name == "Weed" then p:Destroy() end
				end
			end
		end
	end},
	{"Water the fairways", 250, function()
		color(Enum.Material.LeafyGrass, 95, 165, 70)
		color(Enum.Material.Grass, 70, 115, 52)
		local plaza = workspace:FindFirstChild("PlazaGround", true)
		if plaza then plaza.Color = Color3.fromRGB(70, 115, 52) end
	end},
	{"Restore the greens", 500, function()
		color(Enum.Material.Snow, 110, 200, 90)
		local map = workspace:FindFirstChild("ValleyMap")
		if map then
			for _, p in map:GetDescendants() do
				if p:IsA("BasePart") and p.Name == "Flag" then
					p.Color = Color3.fromRGB(220, 45, 50)
				elseif p:IsA("BasePart") and p.Name == "FlagPole" then
					p.Color = Color3.fromRGB(245, 240, 200)
				end
			end
		end
	end},
	{"Restore the pro shop", 900, function()
		local unlocks = ServerStorage:FindFirstChild("Unlocks")
		local new = unlocks and unlocks:FindFirstChild("ProShop")
		local old = workspace:FindFirstChild("ProShop_Old")
		if new and old then
			new:Clone().Parent = workspace
			old:Destroy()
		else
			warn("ProShop is missing from ServerStorage > Unlocks")
		end
	end},
	{"Fresh white bunkers", 1400, function()
		color(Enum.Material.Sand, 250, 245, 230)
		color(Enum.Material.Concrete, 205, 198, 185)
	end},
	{"Grand reopening: bring out the sun", 2000, function()
		Lighting.Brightness = 2.5
		Lighting.OutdoorAmbient = Color3.fromRGB(135, 140, 145)
		local clouds = Terrain:FindFirstChildOfClass("Clouds")
		if clouds then
			clouds.Cover = 0.45
			clouds.Color = Color3.new(1, 1, 1)
		end
		local air = Lighting:FindFirstChildOfClass("Atmosphere")
		if air then air.Density = 0.25 end
	end},
}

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

-- Upgrade pad
local busy = false
local function refreshPad()
	local up = UPGRADES[rating]
	local label = pad.Price:FindFirstChildOfClass("TextLabel")
	if up then
		label.Text = up[1] .. "\n$" .. up[2]
	else
		label.Text = "Course fully restored!"
		pad.Color = Color3.fromRGB(235, 195, 80)
	end
end
pad.Touched:Connect(function(hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	local up = UPGRADES[rating]
	if busy or not player or not up then return end
	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Cash")
	if not cash or cash.Value < up[2] then return end
	busy = true
	cash.Value -= up[2]
	local ok, problem = pcall(up[3])
	if not ok then warn("Upgrade problem: " .. tostring(problem)) end
	rating += 1
	publish()
	refreshPad()
	task.wait(2)
	busy = false
end)

-- Golfers
local rng = Random.new()
local function sendGolfer()
	local roll = rng:NextNumber()
	local kind = roll < 0.45 and "range" or roll < 0.8 and "nine" or "full"
	local seed = rng:NextInteger(1, 1000000)
	local visit = Routes.build(kind, seed)
	local golfer = Instance.new("Configuration")
	golfer.Name = "Golfer"
	golfer:SetAttribute("Kind", kind)
	golfer:SetAttribute("Seed", seed)
	golfer:SetAttribute("Start", workspace:GetServerTimeNow())
	golfer.Parent = active
	task.delay(visit.payTime, function()
		local paid = fee()
		golfer:SetAttribute("Paid", paid)
		payEveryone(paid)
	end)
	task.delay(visit.total, function()
		golfer:Destroy()
	end)
end

publish()
refreshPad()
task.wait(2)
while true do
	if #active:GetChildren() < MAX_GOLFERS then sendGolfer() end
	task.wait(SECONDS_BETWEEN[rating])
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
	g.list = {g.torso, g.head, g.cap, g.legL, g.legR, g.armL, g.armR, g.club, g.clubHead}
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
	elseif s.action == "pay" then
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

	-- Ball
	local ballCF = FAR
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
		info.Text = string.format("  Course rating %d/7   |   Golfers %d   |   $%d each  ", rating, #active:GetChildren(), workspace:GetAttribute("GreenFee") or 0)
		-- The rain stops at the grand reopening
		local cloud = workspace:FindFirstChild("RainCloud")
		local rain = cloud and cloud:FindFirstChildOfClass("ParticleEmitter")
		if rain and rating >= 7 then rain.Rate = 0 end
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

print("Attendant, golfers and upgrades ready")
