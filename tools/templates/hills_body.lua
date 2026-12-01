
local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local rng = Random.new(9)
local X0, Z0, NX, NZ = -560, -432, 310, 361 -- map corner and size in 4-stud cells
local GX, GZ, STEP = 53, 61, 24 -- elevation grid

-- Put earlier maps and the flat ground away
local function stash(item)
	if not item then return end
	if item:GetAttribute("HillsMap") then
		item:Destroy()
		return
	end
	local folder = ServerStorage:FindFirstChild("MapBackup")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "MapBackup"
		folder.Parent = ServerStorage
	end
	item.Parent = folder
end
for _, name in {"ValleyMap", "CourseMap", "Hole1_Old", "Hole1", "Buttons", "Baseplate"} do
	stash(workspace:FindFirstChild(name))
end
for _, s in game:GetService("ServerScriptService"):GetChildren() do
	if s:IsA("Script") and s.Source:find("STARTING_CASH", 1, true) then
		s.Enabled = false
	end
end

-- Elevation lookup (smooth between grid points)
local function sample(i, j)
	i = math.clamp(i, 0, GX - 1)
	j = math.clamp(j, 0, GZ - 1)
	return tonumber(ELEV[j + 1]:sub(i * 2 + 1, i * 2 + 2), 36) / 10 + ELEV_BASE
end
local function cubic(a, b, c, d, t)
	return b + 0.5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))
end
local function elevation(x, z)
	local fx, fz = (x + 560) / STEP, (z + 430) / STEP
	local i, j = math.floor(fx), math.floor(fz)
	local rows = {}
	for n = -1, 2 do
		rows[n + 2] = cubic(sample(i - 1, j + n), sample(i, j + n), sample(i + 1, j + n), sample(i + 2, j + n), fx - i)
	end
	return cubic(rows[1], rows[2], rows[3], rows[4], fz - j)
end

local height, paint = {}, {}
for i = 1, NX do
	height[i], paint[i] = {}, {}
	for j = 1, NZ do
		height[i][j] = elevation(X0 + i * 4 - 2, Z0 + j * 4 - 2)
		paint[i][j] = M.Grass
	end
end
task.wait()

-- Cells inside an outline. rings = { {x,z,x,z,...}, ... }
local function cellsIn(rings)
	local cells, low, high = {}, math.huge, -math.huge
	for _, r in rings do
		for i = 2, #r, 2 do
			low = math.min(low, r[i])
			high = math.max(high, r[i])
		end
	end
	for j = math.max(1, math.floor((low - Z0) / 4)), math.min(NZ, math.ceil((high - Z0) / 4) + 1) do
		local mid = Z0 + j * 4 - 2
		local hits = {}
		for _, r in rings do
			local n = #r
			for i = 1, n, 2 do
				local x1, z1 = r[i], r[i + 1]
				local k = (i + 2 > n) and 1 or i + 2
				local x2, z2 = r[k], r[k + 1]
				if (z1 > mid) ~= (z2 > mid) then
					table.insert(hits, x1 + (mid - z1) * (x2 - x1) / (z2 - z1))
				end
			end
		end
		table.sort(hits)
		for h = 1, #hits - 1, 2 do
			for i = math.max(1, math.ceil((hits[h] - X0 + 2) / 4)), math.min(NX, math.floor((hits[h + 1] - X0 + 2) / 4)) do
				table.insert(cells, {i, j})
			end
		end
	end
	return cells
end

-- Cells within `width / 2` of a line
local function cellsNear(pts, width)
	local cells, r = {}, width / 2
	for n = 1, #pts - 3, 2 do
		local ax, az, bx, bz = pts[n], pts[n + 1], pts[n + 2], pts[n + 3]
		local dx, dz = bx - ax, bz - az
		local len = math.max(dx * dx + dz * dz, 0.01)
		for i = math.max(1, math.floor((math.min(ax, bx) - r - X0) / 4)), math.min(NX, math.ceil((math.max(ax, bx) + r - X0) / 4) + 1) do
			for j = math.max(1, math.floor((math.min(az, bz) - r - Z0) / 4)), math.min(NZ, math.ceil((math.max(az, bz) + r - Z0) / 4) + 1) do
				local x, z = X0 + i * 4 - 2, Z0 + j * 4 - 2
				local t = math.clamp(((x - ax) * dx + (z - az) * dz) / len, 0, 1)
				local ex, ez = x - ax - t * dx, z - az - t * dz
				if ex * ex + ez * ez <= r * r then
					table.insert(cells, {i, j})
				end
			end
		end
	end
	return cells
end

local function paintCells(cells, material)
	for _, c in cells do
		paint[c[1]][c[2]] = material
	end
end

-- keep = how much of the original slope stays (0 is level)
local function level(cells, keep)
	if #cells == 0 then return end
	local total = 0
	for _, c in cells do
		total = total + height[c[1]][c[2]]
	end
	local mean = total / #cells
	for _, c in cells do
		height[c[1]][c[2]] = mean + (height[c[1]][c[2]] - mean) * keep
	end
end

local function lower(cells, depth)
	local seen = {}
	for _, c in cells do
		local key = c[1] * 1000 + c[2]
		if not seen[key] then
			seen[key] = true
			height[c[1]][c[2]] = height[c[1]][c[2]] - depth
		end
	end
end

local function blur()
	local new = {}
	for i = 1, NX do
		new[i] = {}
		for j = 1, NZ do
			local total, count = 0, 0
			for a = math.max(1, i - 1), math.min(NX, i + 1) do
				for b = math.max(1, j - 1), math.min(NZ, j + 1) do
					total = total + height[a][b]
					count = count + 1
				end
			end
			new[i][j] = total / count
		end
	end
	height = new
	task.wait()
end

-- Paint surfaces and level the important ones
local function each(list, material, keep)
	for _, f in list do
		local cells = cellsIn(f)
		paintCells(cells, material)
		if keep then level(cells, keep) end
	end
end
-- Flat pad for the spawn, sign and pro shop
for i = 1, NX do
	for j = 1, NZ do
		local x, z = X0 + i * 4 - 2, Z0 + j * 4 - 2
		local dx = math.max(-60 - x, x - 88, 0)
		local dz = math.max(-54 - z, z - 24, 0)
		local t = math.clamp(math.sqrt(dx * dx + dz * dz) / 50, 0, 1)
		t = t * t * (3 - 2 * t)
		height[i][j] = -1 + (height[i][j] + 1) * t
	end
end
each(RANGE, M.LeafyGrass)
each(FAIRWAYS, M.LeafyGrass)
each(MINI, M.Ground, 0)
each(PARKING, M.Asphalt, 0.3)
each(SHELTER, M.Ground, 0.1)
for _, r in ROADS do
	paintCells(cellsNear(r[2], r[1] + 2), M.Asphalt)
end
for _, p in PATHS do
	paintCells(cellsNear(p, 8), M.Concrete)
end
each(TEES, M.Snow, 0)
each(GREENS, M.Snow, 0.25)

blur()
blur()
for _, f in BUNKERS do
	local cells = cellsIn(f)
	paintCells(cells, M.Sand)
	lower(cells, 3)
end
for _, f in POND do
	local cells = cellsIn(f)
	paintCells(cells, M.Mud)
	level(cells, 0)
	lower(cells, 5)
end
for _, s in STREAM do
	paintCells(cellsNear(s, 12), M.Mud)
	lower(cellsNear(s, 10), 5)
end
blur()

-- Write the terrain
Terrain:Clear()
Terrain:SetMaterialColor(M.Grass, rgb(110, 102, 60))
Terrain:SetMaterialColor(M.LeafyGrass, rgb(140, 130, 70))
Terrain:SetMaterialColor(M.Snow, rgb(112, 124, 60))
Terrain:SetMaterialColor(M.Sand, rgb(160, 138, 100))
Terrain:SetMaterialColor(M.Mud, rgb(84, 70, 52))
Terrain:SetMaterialColor(M.Ground, rgb(98, 90, 62))
Terrain:SetMaterialColor(M.Asphalt, rgb(72, 72, 70))
Terrain:SetMaterialColor(M.Concrete, rgb(132, 124, 110))
local CHUNK = 60
for ci = 0, NX - 1, CHUNK do
	for cj = 0, NZ - 1, CHUNK do
		local w, d = math.min(CHUNK, NX - ci), math.min(CHUNK, NZ - cj)
		local low, high = math.huge, -math.huge
		for i = 1, w do
			for j = 1, d do
				low = math.min(low, height[ci + i][cj + j])
				high = math.max(high, height[ci + i][cj + j])
			end
		end
		local y0 = math.floor(low / 4) * 4 - 16
		local ny = math.ceil((high - y0) / 4) + 2
		local materials, occupancy = table.create(w), table.create(w)
		for i = 1, w do
			materials[i], occupancy[i] = table.create(ny), table.create(ny)
			for y = 1, ny do
				local mrow, orow = table.create(d), table.create(d)
				local bottom = y0 + (y - 1) * 4
				for j = 1, d do
					local o = math.clamp((height[ci + i][cj + j] - bottom) / 4, 0, 1)
					orow[j] = o
					mrow[j] = (o > 0) and paint[ci + i][cj + j] or M.Air
				end
				materials[i][y], occupancy[i][y] = mrow, orow
			end
		end
		local corner = V(X0 + ci * 4, y0, Z0 + cj * 4)
		Terrain:WriteVoxels(Region3.new(corner, corner + V(w * 4, ny * 4, d * 4)), 4, materials, occupancy)
		task.wait()
	end
end
task.wait(0.5)

-- Objects sit on the terrain
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = {Terrain}
local function ground(x, z)
	local hit = workspace:Raycast(V(x, 300, z), V(0, -700, 0), rayParams)
	if hit then return hit.Position.Y end
	local i = math.clamp(math.ceil((x - X0) / 4), 1, NX)
	local j = math.clamp(math.ceil((z - Z0) / 4), 1, NZ)
	return height[i][j]
end
local function on(x, z, up)
	return V(x, ground(x, z) + (up or 0), z)
end

local map = Instance.new("Model")
map.Name = "ValleyMap"
map:SetAttribute("HillsMap", true)
local parent = map
local function group(name)
	parent = Instance.new("Model")
	parent.Name = name
	parent.Parent = map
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
	return p
end
local function rot(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function pole(name, frame, tall, width, color, material)
	add(name, V(tall, width, width), frame * CFrame.new(0, tall / 2, 0) * rot(0, 0, 90), color, material, true, Enum.PartType.Cylinder)
end
local function text(part, value)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = value
	label.TextScaled = true
	label.TextColor3 = rgb(225, 215, 185)
	label.Parent = gui
end
local function center(ring)
	local x, z, n = 0, 0, #ring / 2
	for i = 1, #ring, 2 do
		x = x + ring[i] / n
		z = z + ring[i + 1] / n
	end
	return x, z
end

group("Plaza")
add("PlazaGround", V(124, 6, 58), CFrame.new(16, -3, -13), rgb(110, 102, 60), M.Grass, true)

group("Bridges")
for _, b in BRIDGES do
	local n = #b
	local a, c = V(b[1], 0, b[2]), V(b[n - 1], 0, b[n])
	local dir = (c - a).Unit
	a, c = a - dir * 8, c + dir * 8
	a, c = on(a.X, a.Z, 0.4), on(c.X, c.Z, 0.4)
	add("Bridge", V(8, 0.8, (c - a).Magnitude + 2), CFrame.lookAt((a + c) / 2, c), rgb(90, 68, 48), M.WoodPlanks, true)
end

group("DrivingRange")
local rx = center(RANGE[1][1])
for i = 1, 4 do
	local x, z = rx - 30 + i * 12, 110 + i * 91
	local sign = add("DistanceSign", V(10, 5, 0.4), CFrame.new(on(x, z, 5)) * rot(0, 0, rng:NextNumber(-14, 14)), rgb(120, 110, 90), M.WoodPlanks)
	text(sign, tostring(i * 50))
	add("SignPost", V(0.6, 6, 0.6), CFrame.new(on(x, z + 0.6, 1.5)), rgb(80, 60, 42), M.Wood)
end
for i = 1, 70 do
	add("RangeBall", V(0.5, 0.5, 0.5), CFrame.new(on(rx + rng:NextNumber(-60, 60), rng:NextNumber(170, 430), 0.2)), rgb(205, 200, 180), M.SmoothPlastic, false, Enum.PartType.Ball)
end
for _, f in SHELTER do
	local r = f[1]
	local total = 0
	for i = 1, #r, 2 do
		total = total + ground(r[i], r[i + 1]) / (#r / 2)
	end
	for _, c in cellsIn(f) do
		add("RangeRoof", V(4, 0.4, 4), CFrame.new(X0 + c[1] * 4 - 2, total + 11, Z0 + c[2] * 4 - 2), rgb(95, 72, 55), M.CorrodedMetal, true)
	end
	for i = 1, #r, 2 do
		local y = ground(r[i], r[i + 1]) - 1
		pole("RangePost", CFrame.new(r[i], y, r[i + 1]), total + 11 - y, 0.8, rgb(85, 65, 50), M.Wood)
	end
end

group("MiniGolf")
for _, f in MINI do
	local cx, cz = center(f[1])
	for row = -1, 1 do
		for col = -1, 1 do
			local c = CFrame.new(on(cx + col * 18, cz + row * 22, 0.2)) * rot(0, rng:NextNumber(-25, 25), 0)
			add("MiniFelt", V(6, 0.6, 14), c, rgb(70, 110, 80), M.Fabric, true)
			add("MiniRail", V(0.5, 1.4, 14), c * CFrame.new(-3.2, 0.3, 0), rgb(105, 75, 55), M.Wood, true)
			add("MiniRail", V(0.5, 1.4, 14), c * CFrame.new(3.2, 0.3, 0), rgb(105, 75, 55), M.Wood, true)
		end
	end
end

-- Cups, flags, signs and weeds: {number, par, yards, line, green x, green z}
for _, h in HOLES do
	group("Hole" .. h[1])
	local pts, gx, gz = h[4], h[5], h[6]
	add("Cup", V(1, 4, 4), CFrame.new(on(gx, gz, -0.3)) * rot(0, 0, 90), rgb(15, 15, 15), M.SmoothPlastic, false, Enum.PartType.Cylinder)
	local flag = CFrame.new(on(gx, gz, -1)) * rot(rng:NextNumber(-8, 8), rng:NextNumber(0, 360), rng:NextNumber(6, 16))
	pole("FlagPole", flag, 13, 0.3, rgb(110, 85, 60), M.CorrodedMetal)
	add("Flag", V(2, 1.2, 0.1), flag * CFrame.new(1, 11.5, 0), rgb(120, 70, 65), M.Fabric)

	local start = V(pts[1], 0, pts[2])
	local dir = (V(pts[3], 0, pts[4]) - start).Unit
	local side = dir:Cross(V(0, 1, 0))
	local s = start + side * 12
	local spot = on(s.X, s.Z, 4)
	local sign = add("HoleSign", V(7, 3.5, 0.4), CFrame.lookAt(spot, spot - dir) * rot(0, 0, rng:NextNumber(-9, 9)), rgb(95, 78, 58), M.WoodPlanks)
	text(sign, "HOLE " .. h[1] .. "\nPAR " .. h[2] .. "  " .. h[3] .. " YDS")
	add("SignPost", V(0.5, 5, 0.5), CFrame.new(spot - V(0, 2.5, 0) + dir * 0.5), rgb(80, 60, 42), M.Wood, true)

	for i = 1, #pts - 3, 2 do
		local a, b = V(pts[i], 0, pts[i + 1]), V(pts[i + 2], 0, pts[i + 3])
		local across = (b - a).Unit:Cross(V(0, 1, 0))
		for _ = 1, math.floor((b - a).Magnitude / 5) do
			local tall = rng:NextNumber(1, 2.8)
			local p = a:Lerp(b, rng:NextNumber(0.1, 0.85)) + across * rng:NextNumber(-28, 28)
			add("Weed", V(0.2, tall, 0.2), CFrame.new(on(p.X, p.Z, tall / 2 - 0.3)) * rot(rng:NextNumber(-18, 18), 0, rng:NextNumber(-18, 18)), rgb(100, 102, 50), M.Grass)
		end
	end
end

group("DeadTrees")
local bark = rgb(75, 62, 50)
for i = 1, #TREES, 2 do
	local tall = rng:NextNumber(15, 27)
	local frame = CFrame.new(on(TREES[i], TREES[i + 1], -1.5)) * rot(rng:NextNumber(-9, 9), rng:NextNumber(0, 360), rng:NextNumber(-9, 9))
	pole("Trunk", frame, tall, 1.8, bark, M.Wood)
	for n = 1, 3 do
		add("Branch", V(0.5, 6, 0.5), frame * CFrame.new(0, tall * (0.4 + n * 0.15), 0) * rot(0, n * 115, 0) * rot(0, 0, 50) * CFrame.new(0, 3, 0), bark, M.Wood)
	end
end

map.Parent = workspace
print("Hills built: " .. #map:GetDescendants() .. " objects")
