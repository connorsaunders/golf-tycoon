-- COMMAND BAR. First shop move. Replaced by build/04.
local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain
local SCALE = 1.4

local oldShop = workspace:FindFirstChild("ProShop_Old")
assert(oldShop, "ProShop_Old is not in Workspace")
local unlocks = ServerStorage:FindFirstChild("Unlocks")
local shops = {oldShop, unlocks and unlocks:FindFirstChild("ProShop")}

-- Match the hills, or sit on flat ground if there are none
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {Terrain}
local function ground(p)
	local hit = workspace:Raycast(Vector3.new(p.X, 300, p.Z), Vector3.new(0, -700, 0), params)
	return hit and hit.Position.Y
end
local hilly = ground(Vector3.new(60, 0, 108)) ~= nil
local floorHeight = hilly and 7 or 0.3
local site = CFrame.new(53, floorHeight, 79) * CFrame.Angles(0, math.rad(-73.7), 0)

-- Foundation and entrance ramp
local previous = workspace:FindFirstChild("ProShopBase")
if previous then previous:Destroy() end
local base = Instance.new("Model")
base.Name = "ProShopBase"
local function add(name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = base
end
if hilly then
	Terrain:FillBlock(site * CFrame.new(-4, 14, 0), Vector3.new(58, 30, 44), Enum.Material.Air)
end
add("Foundation", Vector3.new(56.5, 16, 42), site * CFrame.new(-3.75, -8, 0), Color3.fromRGB(125, 118, 105), Enum.Material.Concrete)
if hilly then
	local top = (site * CFrame.new(-31.5, -0.5, 0)).Position
	local bottom = (site * CFrame.new(-48, 0, 0)).Position
	bottom = Vector3.new(bottom.X, (ground(bottom) or 0) - 0.4, bottom.Z)
	add("Ramp", Vector3.new(12, 1, (top - bottom).Magnitude + 2), CFrame.lookAt((top + bottom) / 2, bottom), Color3.fromRGB(125, 118, 105), Enum.Material.Concrete)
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
		button.CFrame = site * CFrame.new(-27, 0.25, 0)
	end
end

print("Pro shop moved")
