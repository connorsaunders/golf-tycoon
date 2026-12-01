-- COMMAND BAR. Invented flat Hole 1. Replaced by build/03.
local ServerStorage = game:GetService("ServerStorage")
local V = Vector3.new
local rgb = Color3.fromRGB
local M = Enum.Material

local function getFolder(parent, name)
	local folder = parent:FindFirstChild(name)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

local unlocks = getFolder(ServerStorage, "Unlocks")
local buttons = getFolder(workspace, "Buttons")

local function clear(item)
	if item:GetAttribute("Generated") then
		item:Destroy()
	else
		item.Parent = getFolder(ServerStorage, "Hole1Backup")
	end
end

for _, name in {"Hole1_Old", "Hole1", "Fairway", "Tee", "Green"} do
	local item = workspace:FindFirstChild(name)
	if item then clear(item) end
end
local oldUnlock = unlocks:FindFirstChild("Hole1")
if oldUnlock then clear(oldUnlock) end
for _, item in buttons:GetChildren() do
	if item:GetAttribute("Unlocks") == "Hole1" then clear(item) end
end

local model

local function add(name, size, cf, color, material, solid, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = solid == true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	return part
end

local function at(x, y, z, rx, ry, rz)
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

local function disc(name, x, z, diameter, top, color, material, solid)
	return add(name, V(0.4, diameter, diameter), at(x, top - 0.2, z, 0, 0, 90), color, material, solid, Enum.PartType.Cylinder)
end

local function pole(name, x, height, z, width, color, material, rx, rz)
	local base = at(x, 0, z, rx, 0, rz)
	add(name, V(height, width, width), base * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), color, material, true, Enum.PartType.Cylinder)
	return base
end

local function build(restored)
	local rng = Random.new(18)
	model = Instance.new("Model")
	model.Name = restored and "Hole1" or "Hole1_Old"
	model:SetAttribute("Generated", true)

	-- Rough, fairway and tee
	add("Rough", V(90, 0.2, 180), at(0, 0, -118), restored and rgb(45, 105, 45) or rgb(105, 98, 58), M.Grass, true)
	for i = 1, 15 do
		local color
		if restored then
			color = (i % 2 == 0) and rgb(80, 165, 65) or rgb(95, 185, 75)
		else
			local shade = rng:NextInteger(-10, 10)
			color = rgb(130 + shade, 120 + shade, 65 + shade)
		end
		add("Fairway", V(30, 0.2, 10), at(0, 0.1, -20 - i * 10), color, M.Grass, true)
	end
	add("Tee", V(12, 0.4, 12), at(0, 0.2, -32), restored and rgb(70, 155, 60) or rgb(100, 105, 55), M.Grass, true)

	-- Green and cup
	disc("Fringe", 0, -175, 48, 0.3, restored and rgb(65, 145, 60) or rgb(120, 112, 62), M.Grass, true)
	disc("Green", 0, -175, 40, 0.4, restored and rgb(110, 205, 90) or rgb(115, 120, 60), M.Grass, true)
	disc("Cup", 0, -175, 4, 0.45, rgb(15, 15, 15), M.SmoothPlastic, false)

	-- Flag
	local flag = pole("FlagPole", 0, 12, -175, 0.3, restored and rgb(245, 240, 200) or rgb(110, 85, 60), restored and M.SmoothPlastic or M.CorrodedMetal, restored and 0 or 8, restored and 0 or 18)
	add("Flag", restored and V(4, 2.5, 0.1) or V(2, 1.2, 0.1), flag * CFrame.new(restored and 2 or 1, 10.5, 0), restored and rgb(220, 45, 50) or rgb(120, 70, 65), M.Fabric, false)

	-- Bunkers
	local sand = restored and rgb(250, 245, 230) or rgb(125, 105, 75)
	for i, b in {{-27, -158, 14}, {-31, -165, 11}, {28, -165, 15}, {30, -156, 11}, {20, -112, 12}} do
		disc("Bunker", b[1], b[2], b[3], 0.32 + i * 0.01, sand, restored and M.Sand or M.Mud, true)
	end

	-- Pond, or a dried mud hole
	disc("PondEdge", -28, -100, 28, 0.25, restored and rgb(160, 155, 145) or rgb(90, 75, 55), restored and M.Slate or M.Mud, true)
	disc("Pond", -28, -100, 24, 0.3, restored and rgb(60, 140, 190) or rgb(70, 60, 45), restored and M.Glass or M.Mud, true)

	-- Trees
	for _, side in {-1, 1} do
		for i = 0, 8 do
			local x = side * rng:NextNumber(40, 50)
			local z = -42 - i * 20 + rng:NextNumber(-4, 4)
			local height = rng:NextNumber(16, 26)
			if restored then
				pole("Trunk", x, height, z, 2, rgb(95, 65, 45), M.Wood)
				for n = 0, 2 do
					local width = 13 - n * 3
					add("Pine", V(width, width, width), at(x, height * 0.6 + n * 5, z), rgb(35, 90 + n * 8, 50), M.Grass, false, Enum.PartType.Ball)
				end
			else
				local trunk = pole("DeadTrunk", x, height * 0.7, z, 1.6, rgb(75, 62, 50), M.Wood, rng:NextNumber(-10, 10), rng:NextNumber(-12, 12))
				for n = 1, 3 do
					local y = height * (0.25 + n * 0.12)
					add("Branch", V(0.5, 5, 0.5), trunk * CFrame.new(0, y, 0) * CFrame.Angles(0, math.rad(n * 115), math.rad(50)) * CFrame.new(0, 2.5, 0), rgb(75, 62, 50), M.Wood, false)
				end
			end
		end
	end

	if restored then
		-- Flowers and tee markers
		local blooms = {rgb(235, 85, 150), rgb(250, 150, 190), rgb(245, 245, 245), rgb(205, 55, 110)}
		for _, side in {-1, 1} do
			for i = 1, 22 do
				local size = rng:NextNumber(2.5, 4.5)
				add("Flowers", V(size, size, size), at(side * rng:NextNumber(34, 38), size * 0.3, -35 - i * 7), blooms[rng:NextInteger(1, #blooms)], M.Grass, false, Enum.PartType.Ball)
			end
		end
		for _, x in {-4, 4} do
			add("TeeMarker", V(0.8, 0.8, 0.8), at(x, 0.8, -35), rgb(245, 245, 245), M.SmoothPlastic, false, Enum.PartType.Ball)
		end
	else
		-- Dirt patches and weeds
		for i = 1, 16 do
			disc("DirtPatch", rng:NextNumber(-12, 12), rng:NextNumber(-155, -42), rng:NextNumber(3, 9), 0.22 + i * 0.004, rgb(95, 78, 52), M.Ground, true)
		end
		for i = 1, 130 do
			local height = rng:NextNumber(0.6, 2.5)
			add("Weed", V(0.2, height, 0.2), at(rng:NextNumber(-35, 35), height / 2, rng:NextNumber(-195, -42), rng:NextNumber(-18, 18), 0, rng:NextNumber(-18, 18)), rgb(100, 102, 50), M.Grass, false)
		end
	end

	-- Hole sign
	local signFrame = at(11, 4, -30, 0, 0, restored and 0 or -10)
	add("SignPost", V(0.5, 4, 0.5), at(11, 2, -30.5), rgb(80, 60, 42), M.Wood, true)
	local sign = add("HoleSign", V(6, 3, 0.4), signFrame, restored and rgb(25, 75, 45) or rgb(95, 78, 58), M.WoodPlanks, false)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = restored and "HOLE 1\nPAR 3" or "H LE 1"
	label.TextScaled = true
	label.TextColor3 = rgb(240, 230, 200)
	label.Parent = gui

	model.Parent = restored and unlocks or workspace
end

build(false)
build(true)

-- Buy button and price
local button = Instance.new("Part")
button.Name = "BuyHole1"
button.Size = V(6, 0.5, 6)
button.Position = V(0, 0.25, -15)
button.Anchored = true
button.Color = rgb(80, 200, 100)
button:SetAttribute("Generated", true)
button:SetAttribute("Cost", 100)
button:SetAttribute("Income", 5)
button:SetAttribute("Unlocks", "Hole1")
button:SetAttribute("Replaces", "Hole1_Old")
local gui = Instance.new("BillboardGui")
gui.Name = "PriceLabel"
gui.Size = UDim2.fromScale(10, 3)
gui.StudsOffset = V(0, 4, 0)
gui.MaxDistance = 100
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextStrokeTransparency = 0
label.TextScaled = true
label.Text = "Fix Hole 1\n$100"
label.Parent = gui
gui.Parent = button
button.Parent = buttons
