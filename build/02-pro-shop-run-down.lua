-- COMMAND BAR, game stopped. Makes ProShop_Old look derelict. Safe to rerun BEFORE step 04; rerunning after the shop has moved puts pieces in the wrong place.
local shop = workspace:FindFirstChild("ProShop_Old")
assert(shop, "ProShop_Old is not in Workspace")

local previous = shop:FindFirstChild("Decay")
if previous then previous:Destroy() end
local roof = shop:FindFirstChild("Roof")
if roof then roof:Destroy() end

local decay = Instance.new("Model")
decay.Name = "Decay"
local rng = Random.new(7)
local wood = Enum.Material.WoodPlanks
local rust = Enum.Material.CorrodedMetal
local grass = Enum.Material.Grass

local function add(name, size, position, rotation, color, material, solid)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = CFrame.new(position) * CFrame.Angles(math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z))
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = solid == true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = decay
	return part
end

local V = Vector3.new
local darkWood = Color3.fromRGB(70, 55, 42)
local paleWood = Color3.fromRGB(125, 110, 85)
local weed = Color3.fromRGB(95, 100, 50)

-- Broken roof
for i = 1, 8 do
	if i ~= 3 and i ~= 6 then
		local length = (i == 5) and 17 or 28
		local z = (i == 5) and -15 or -10
		add("RoofPlank", V(4, 0.6, length), V(33 + (i - 0.5) * 4.25, 12.8, z), V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-4, 4)), darkWood, wood, true)
	end
end
add("FallenBeam", V(1, 1, 15), V(50, 5.5, -10), V(40, 15, 0), darkWood, wood, true)

-- Crooked sign
local sign = shop:FindFirstChild("ShopSign")
if sign then
	sign.CFrame = CFrame.new(34.75, 10.8, -10) * CFrame.Angles(math.rad(12), 0, 0)
	sign.Color = darkWood
	local label = sign:FindFirstChildWhichIsA("TextLabel", true)
	if label then
		label.Text = "PRO SH P"
		label.TextColor3 = Color3.fromRGB(165, 155, 130)
	end
end

-- Boarded windows
for _, z in {-17.5, -2.5} do
	add("Window", V(0.2, 4, 5), V(34.95, 6, z), V(0, 0, 0), Color3.fromRGB(20, 22, 25), Enum.Material.Slate)
	for i = 1, 3 do
		add("WindowBoard", V(0.3, 0.8, 6.5), V(34.7, 3.5 + i * 1.3, z), V(rng:NextNumber(-18, 18), 0, 0), paleWood, wood)
	end
end

-- Doorway
add("DoorBoard", V(0.3, 0.9, 8), V(34.6, 8, -10), V(-14, 0, 0), paleWood, wood)
add("BrokenDoor", V(0.4, 8.5, 5), V(33.2, 4.4, -4.5), V(0, 0, -16), darkWood, wood)

-- Cracks and vines
for i = 1, 14 do
	local z = rng:NextNumber(-21, 1)
	if z < -13.5 or z > -6.5 then
		add("Crack", V(0.15, rng:NextNumber(1.5, 4), 0.2), V(34.95, rng:NextNumber(2, 11), z), V(rng:NextNumber(-45, 45), 0, 0), Color3.fromRGB(35, 28, 22), Enum.Material.Slate)
	end
end
for i = 1, 10 do
	local height = rng:NextNumber(4, 10)
	add("Vine", V(0.4, height, 0.2), V(rng:NextNumber(37, 63), height / 2, 2.05), V(0, 0, rng:NextNumber(-8, 8)), Color3.fromRGB(60, 75, 40), grass)
end

-- Weeds
for i = 1, 80 do
	local x = rng:NextNumber(29, 34.5)
	local z = rng:NextNumber(-23, 4)
	if z < -14 or z > -6 then
		local height = rng:NextNumber(0.8, 2.6)
		add("Weed", V(0.2, height, 0.2), V(x, height / 2, z), V(rng:NextNumber(-15, 15), 0, rng:NextNumber(-15, 15)), weed, grass)
	end
end

-- Junk
add("Crate", V(3, 3, 3), V(32, 1.5, -18), V(0, 25, 0), paleWood, wood, true)
add("Crate", V(2.5, 2.5, 2.5), V(31.5, 1.25, -21.5), V(0, -10, 0), darkWood, wood, true)
for i, z in {0, 3} do
	local standing = i == 1
	local barrel = add("Barrel", V(4, 2.6, 2.6), V(31, standing and 2 or 1.3, z), V(0, standing and 0 or 35, standing and 90 or 0), Color3.fromRGB(110, 70, 45), rust, true)
	barrel.Shape = Enum.PartType.Cylinder
end
for i = 1, 18 do
	add("Debris", V(rng:NextNumber(1, 4), 0.3, rng:NextNumber(0.5, 1.2)), V(rng:NextNumber(38, 61), 0.6, rng:NextNumber(-20, 0)), V(0, rng:NextNumber(0, 360), rng:NextNumber(-6, 6)), darkWood, wood)
end

decay.Parent = shop
