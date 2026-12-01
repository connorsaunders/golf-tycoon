-- COMMAND BAR. Invented three-hole map. Replaced by build/03.
local ServerStorage = game:GetService("ServerStorage")
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material

-- Put the tycoon away
local stored = workspace:FindFirstChild("Buttons")
if stored then stored.Parent = ServerStorage end
for _, s in game:GetService("ServerScriptService"):GetChildren() do
	if s:IsA("Script") and s.Source:find("STARTING_CASH", 1, true) then
		s.Enabled = false
	end
end

local ground = workspace:FindFirstChild("Baseplate")
if ground then
	ground.Size = V(512, 16, 512)
	ground.Position = V(0, -8, 0)
	ground.Color = rgb(110, 100, 60)
	ground.Material = M.Grass
	local grid = ground:FindFirstChildOfClass("Texture")
	if grid then grid:Destroy() end
end

local previous = workspace:FindFirstChild("CourseMap")
if previous then previous:Destroy() end
local map = Instance.new("Model")
map.Name = "CourseMap"
local rng = Random.new(54)
local parent = map

local function group(name)
	local g = Instance.new("Model")
	g.Name = name
	g.Parent = map
	parent = g
end

local function add(name, size, cf, color, material, solid, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = solid == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
end

local function rot(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function disc(name, frame, x, z, diameter, top, color, material, solid)
	add(name, V(0.4, diameter, diameter), frame * CFrame.new(x, top - 0.2, z) * rot(0, 0, 90), color, material, solid, Enum.PartType.Cylinder)
end

local function pole(name, base, height, width, color, material)
	add(name, V(height, width, width), base * CFrame.new(0, height / 2, 0) * rot(0, 0, 90), color, material, true, Enum.PartType.Cylinder)
end

local function deadTree(frame, x, z)
	local height = rng:NextNumber(12, 20)
	local base = frame * CFrame.new(x, 0, z) * rot(rng:NextNumber(-10, 10), 0, rng:NextNumber(-10, 10))
	pole("DeadTrunk", base, height, 1.6, rgb(75, 62, 50), M.Wood)
	for n = 1, 3 do
		add("Branch", V(0.5, 5, 0.5), base * CFrame.new(0, height * (0.4 + n * 0.15), 0) * rot(0, n * 115, 0) * rot(0, 0, 50) * CFrame.new(0, 2.5, 0), rgb(75, 62, 50), M.Wood)
	end
end

-- Holes 2 and 3
local function buildHole(number, frame, bend)
	group("Hole" .. number .. "_Old")
	local function curve(z)
		return math.sin(math.clamp((-z - 25) / 150, 0, 1) * math.pi) * bend
	end
	add("Rough", V(90, 0.2, 180), frame * CFrame.new(0, 0, -118), rgb(105, 98, 58), M.Grass, true)
	for i = 1, 15 do
		local z = -20 - i * 10
		local shade = rng:NextInteger(-10, 10)
		add("Fairway", V(30, 0.2, 10), frame * CFrame.new(curve(z), 0.1, z), rgb(130 + shade, 120 + shade, 65 + shade), M.Grass, true)
	end
	add("Tee", V(12, 0.4, 12), frame * CFrame.new(0, 0.2, -32), rgb(100, 105, 55), M.Grass, true)
	disc("Fringe", frame, 0, -175, 48, 0.3, rgb(120, 112, 62), M.Grass, true)
	disc("Green", frame, 0, -175, 40, 0.4, rgb(115, 120, 60), M.Grass, true)
	disc("Cup", frame, 0, -175, 4, 0.45, rgb(15, 15, 15), M.SmoothPlastic)
	local flag = frame * CFrame.new(0, 0, -175) * rot(6, 0, 15)
	pole("FlagPole", flag, 12, 0.3, rgb(110, 85, 60), M.CorrodedMetal)
	add("Flag", V(2, 1.2, 0.1), flag * CFrame.new(1, 10.5, 0), rgb(120, 70, 65), M.Fabric)
	for i, b in {{-28, -165, 14}, {28, -170, 15}, {-22, -115, 12}} do
		disc("Bunker", frame, b[1], b[2], b[3], 0.32 + i * 0.01, rgb(125, 105, 75), M.Mud, true)
	end
	for i = 1, 14 do
		local z = rng:NextNumber(-155, -42)
		disc("DirtPatch", frame, curve(z) + rng:NextNumber(-10, 10), z, rng:NextNumber(3, 8), 0.22 + i * 0.004, rgb(95, 78, 52), M.Ground, true)
	end
	for i = 1, 90 do
		local height = rng:NextNumber(0.6, 2.5)
		add("Weed", V(0.2, height, 0.2), frame * CFrame.new(rng:NextNumber(-38, 38), height / 2, rng:NextNumber(-195, -42)) * rot(rng:NextNumber(-18, 18), 0, rng:NextNumber(-18, 18)), rgb(100, 102, 50), M.Grass)
	end
	for _, side in {-1, 1} do
		for i = 0, 7 do
			deadTree(frame, side * rng:NextNumber(38, 43), -48 - i * 20)
		end
	end
end

buildHole(2, CFrame.new(130, 0, -235) * rot(0, 180, 0), 12)
buildHole(3, CFrame.new(202, 0, 110) * rot(0, 90, 0), -12)

-- Roads, parking lot and paths
group("Roads")
local world = CFrame.new()
local function slab(name, x, z, width, length, top, color, material)
	add(name, V(width, 0.2, length), CFrame.new(x, top - 0.1, z), color, material, true)
end
local asphalt, path = rgb(70, 70, 68), rgb(135, 125, 110)
slab("Road", -80, 150, 16, 180, 0.1, asphalt, M.Asphalt)
slab("ParkingLot", -80, 35, 60, 50, 0.11, asphalt, M.Asphalt)
slab("Path", -25, 30, 50, 8, 0.12, path, M.Concrete)
slab("Path", 92, 30, 194, 8, 0.13, path, M.Concrete)
slab("Path", 0, 17, 8, 26, 0.14, path, M.Concrete)
slab("Path", 18, -10, 34, 8, 0.15, path, M.Concrete)
slab("Path", 130, 2, 8, 56, 0.16, path, M.Concrete)
slab("Path", 185, 67, 8, 74, 0.17, path, M.Concrete)
slab("Path", 65, -214, 138, 8, 0.18, path, M.Concrete)
for i = 0, 6 do
	if i ~= 2 and i ~= 5 then
		slab("ParkingLine", -104 + i * 8, 20, 0.4, 14, 0.13, rgb(150, 145, 120), M.SmoothPlastic)
	end
end
for i = 1, 30 do
	add("Crack", V(rng:NextNumber(2, 6), 0.05, 0.25), CFrame.new(rng:NextNumber(-106, -54), 0.14, rng:NextNumber(13, 57)) * rot(0, rng:NextNumber(0, 360), 0), rgb(35, 35, 33), M.Slate)
end

-- Abandoned car
group("AbandonedCar")
local car = CFrame.new(-84, 0, 20) * rot(0, 8, 3)
add("Body", V(6, 2, 12), car * CFrame.new(0, 2, 0), rgb(115, 75, 55), M.CorrodedMetal, true)
add("Cabin", V(5, 2, 6), car * CFrame.new(0, 4, 0.5), rgb(95, 65, 50), M.CorrodedMetal, true)
for _, w in {{-3, -4}, {3, -4}, {-3, 4}} do
	add("Wheel", V(1, 2.4, 2.4), car * CFrame.new(w[1], 1.2, w[2]), rgb(25, 25, 25), M.Rubber, true, Enum.PartType.Cylinder)
end

-- Dry pond and dead woods
group("DeadWoods")
disc("PondEdge", world, -150, -110, 94, 0.2, rgb(90, 75, 55), M.Ground, true)
disc("DryPond", world, -150, -110, 80, 0.26, rgb(70, 60, 45), M.Mud, true)
disc("Puddle", world, -140, -100, 20, 0.3, rgb(65, 75, 70), M.Glass, true)
for i = 1, 45 do
	local angle = rng:NextNumber(0, math.pi * 2)
	local radius = rng:NextNumber(54, 78)
	deadTree(world, -150 + math.cos(angle) * radius, -110 + math.sin(angle) * radius)
end

-- Broken fence, with an entrance gap at the road
group("Fence")
for i = -24, 24 do
	local d = i * 10
	for _, f in {{d, -245, 0}, {d, 245, 0}, {-245, d, 90}, {245, d, 90}} do
		local entrance = f[2] == 245 and math.abs(f[1] + 80) < 16
		if not entrance and rng:NextNumber() > 0.18 then
			local base = CFrame.new(f[1], 0, f[2]) * rot(0, f[3], 0) * rot(rng:NextNumber(-8, 8), 0, 0)
			pole("Post", base, 6, 0.6, rgb(95, 75, 60), M.CorrodedMetal)
			if rng:NextNumber() > 0.25 then
				add("Rail", V(9.6, 0.5, 0.3), base * CFrame.new(5, 4.5, 0) * rot(0, 0, rng:NextNumber(-7, 7)), rgb(105, 85, 65), M.Wood, true)
			end
		end
	end
end

map.Parent = workspace
