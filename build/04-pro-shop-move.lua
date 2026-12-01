-- COMMAND BAR, game stopped. Removes mini golf, moves the shop beside the range and scales it to 1.9x. Safe to rerun; run 05 and 06 again afterward.
local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain
local SCALE = 1.9

local oldShop = workspace:FindFirstChild("ProShop_Old")
assert(oldShop, "ProShop_Old is not in Workspace")
local unlocks = ServerStorage:FindFirstChild("Unlocks")
local shops = {oldShop, unlocks and unlocks:FindFirstChild("ProShop")}

-- Remove the mini golf
local map = workspace:FindFirstChild("ValleyMap")
local mini = map and map:FindFirstChild("MiniGolf")
if mini then mini:Destroy() end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {Terrain}
local function ground(p)
	local hit = workspace:Raycast(Vector3.new(p.X, 300, p.Z), Vector3.new(0, -700, 0), params)
	return hit and hit.Position.Y
end
local hilly = ground(Vector3.new(60, 0, 112)) ~= nil

-- Turn the mini golf dirt back into grass
if hilly then
	for _, r in {{-52, 48, 32, 100}, {-52, 100, -16, 152}, {-16, 100, 28, 116}} do
		local region = Region3.new(Vector3.new(r[1], -60, r[2]), Vector3.new(r[3], 60, r[4]))
		Terrain:ReplaceMaterial(region, 4, Enum.Material.Ground, Enum.Material.Grass)
	end
end

local floorHeight = hilly and 5 or 0.3
local site = CFrame.new(44.5, floorHeight, 78.4) * CFrame.Angles(0, math.rad(-73.7), 0)

-- Bigger foundation and ramp
local previous = workspace:FindFirstChild("ProShopBase")
if previous then previous:Destroy() end
local base = Instance.new("Model")
base.Name = "ProShopBase"
local function add(name, size, cf)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = Color3.fromRGB(125, 118, 105)
	p.Material = Enum.Material.Concrete
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = base
end
if hilly then
	Terrain:FillBlock(site * CFrame.new(-5.5, 14, 0), Vector3.new(81, 30, 61), Enum.Material.Air)
end
add("Foundation", Vector3.new(77.5, 16, 57), site * CFrame.new(-6, -8, 0))
if hilly then
	local top = (site * CFrame.new(-44.3, -0.5, 0)).Position
	local bottom = (site * CFrame.new(-56, 0, 0)).Position
	bottom = Vector3.new(bottom.X, (ground(bottom) or 0) - 0.4, bottom.Z)
	add("Ramp", Vector3.new(16, 1, (top - bottom).Magnitude + 2), CFrame.lookAt((top + bottom) / 2, bottom))
end
base.Parent = workspace

-- Move and enlarge both versions
for _, shop in shops do
	local floor = shop:FindFirstChild("Floor", true)
	if floor then
		shop:ScaleTo(SCALE)
		local target = site * CFrame.new(0, floor.Size.Y / 2, 0)
		shop:PivotTo(target * floor.CFrame:Inverse() * shop:GetPivot())
	else
		warn(shop:GetFullName() .. " has no Floor part, so it was not moved")
	end
end

-- Keep the stored buy button with the shop
for _, place in {workspace, ServerStorage} do
	local button = place:FindFirstChild("BuyProShop", true)
	if button then
		button.CFrame = site * CFrame.new(-38, 0.25, 0)
	end
end

print("Mini golf removed and pro shop enlarged")
