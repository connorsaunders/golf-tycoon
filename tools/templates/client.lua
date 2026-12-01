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
