-- COMMAND BAR, game stopped. Leaves and shrubs on every tree. Safe to rerun.
local map = workspace:FindFirstChild("ValleyMap")
local trees = map and map:FindFirstChild("DeadTrees")
assert(trees, "ValleyMap > DeadTrees was not found")

local SHRUBS_PER_TREE = 4
local rng = Random.new(21)
local rgb = Color3.fromRGB

local previous = map:FindFirstChild("Foliage")
if previous then previous:Destroy() end
local foliage = Instance.new("Model")
foliage.Name = "Foliage"

local leafColors = {rgb(72, 98, 48), rgb(86, 110, 52), rgb(60, 88, 46), rgb(102, 116, 54), rgb(128, 122, 56)}
local shrubColors = {rgb(66, 88, 44), rgb(82, 96, 48), rgb(98, 102, 52), rgb(112, 104, 58)}

local function ball(name, size, position, color, shadow)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(size, size, size)
	p.CFrame = CFrame.new(position) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
	p.Color = color
	p.Material = Enum.Material.LeafyGrass
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = shadow
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = foliage
end

-- Shrubs only go where the ground is rough grass
local ground = {workspace.Terrain}
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then table.insert(ground, baseplate) end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = ground
local function grassAt(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -700, 0), params)
	if hit and hit.Material == Enum.Material.Grass then
		return hit.Position
	end
	return nil
end

local count = 0
for _, trunk in trees:GetChildren() do
	if trunk.Name == "Trunk" and trunk:IsA("BasePart") then
		count += 1
		local tall = trunk.Size.X
		local top = (trunk.CFrame * CFrame.new(tall / 2, 0, 0)).Position
		local bottom = (trunk.CFrame * CFrame.new(-tall / 2, 0, 0)).Position
		local color = leafColors[rng:NextInteger(1, #leafColors)]

		-- Crown
		ball("Leaves", tall * 0.5, top, color, true)
		local start = rng:NextNumber(0, math.pi * 2)
		for n = 1, 5 do
			local angle = start + n * math.pi * 2 / 5
			local reach = tall * rng:NextNumber(0.2, 0.27)
			local drop = tall * rng:NextNumber(0.08, 0.22)
			local shade = color:Lerp(leafColors[rng:NextInteger(1, #leafColors)], 0.3)
			ball("Leaves", tall * rng:NextNumber(0.34, 0.44), top + Vector3.new(math.cos(angle) * reach, -drop, math.sin(angle) * reach), shade, n % 2 == 0)
		end

		-- Shrubs
		for _ = 1, SHRUBS_PER_TREE do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = rng:NextNumber(2, 6)
			local spot = grassAt(bottom.X + math.cos(angle) * distance, bottom.Z + math.sin(angle) * distance)
			if spot then
				local size = rng:NextNumber(1.8, 3.6)
				local shrub = shrubColors[rng:NextInteger(1, #shrubColors)]
				ball("Shrub", size, spot + Vector3.new(0, size * 0.25, 0), shrub, false)
				ball("Shrub", size * 0.7, spot + Vector3.new(size * 0.4, size * 0.15, size * 0.3), shrub:Lerp(rgb(130, 125, 70), 0.2), false)
			end
		end

		if count % 40 == 0 then task.wait() end
	end
end

foliage.Parent = map
print("Added foliage to " .. count .. " trees: " .. #foliage:GetChildren() .. " pieces")
