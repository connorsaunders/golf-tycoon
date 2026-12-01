-- Parking lot and arriving cars. Paste into the Studio Command Bar while the game is stopped. Run after the hills and pro shop scripts.
local ARRIVE = {-545.7,-5.6,-447.7,-56.6,-403.5,-56.5,-329.6,-40.5,-270.8,-24.5,-243.3,-11.7,-205.0,12.4,-140.8,29.5,-78.5,53.5,-51.3,48.5,43.7,17.5,63.5,18.6,80.7,24.3,91.3,33.9,94.2,43.5}
local LEAVE = {101.2,49.0,97.2,36.6,94.7,30.1,83.3,19.7,64.5,13.4,42.3,12.5,-52.7,43.5,-77.5,48.5,-139.2,24.5,-203.0,7.6,-240.7,-16.3,-269.2,-29.5,-328.4,-45.5,-402.5,-61.5,-463.9,-83.8,-548.9,-39.8}

local RS = game:GetService("ReplicatedStorage")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local Terrain = workspace.Terrain
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local rng = Random.new(3)

for _, spot in {{workspace, "CarPark"}, {RS, "TrafficCars"}, {SPS, "ArrivingCars"}} do
	local item = spot[1]:FindFirstChild(spot[2])
	if item then item:Destroy() end
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = {Terrain}
local function ground(x, z)
	local hit = workspace:Raycast(V(x, 300, z), V(0, -700, 0), rayParams)
	return hit and hit.Position.Y
end
assert(ground(-200, 8), "Run the hills script first")

local map = Instance.new("Model")
map.Name = "CarPark"
local parent = map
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

-- Lot frame: u runs along the lot, v runs across it
local LOT = 9.2
local lot = CFrame.fromMatrix(V(70, LOT, 35), V(0.9718, 0, -0.2361), V(0, 1, 0), V(0.2361, 0, 0.9718))
local function L(u, v, y)
	return lot * CFrame.new(u, y or 0, v)
end
local function P(u, v)
	local p = L(u, v).Position
	return p.X, p.Z
end

local asphalt, white, curb = rgb(62, 62, 64), rgb(225, 225, 215), rgb(160, 155, 145)

-- Lot surface
Terrain:FillBlock(L(58, 33, 14.8), V(114, 30, 68), M.Air)
local pavement = {add("Asphalt", V(112, 14, 66), L(58, 33, -7), asphalt, M.Asphalt, true)}

-- Driveway ramp up to the lot
local rx, rz = P(24, 10)
local pts = {{22, 22}, {43, 15}, {64, 16}, {82, 22}, {93, 32}, {rx, rz}}
local total, lengths = 0, {}
for i = 1, #pts - 1 do
	lengths[i] = (V(pts[i + 1][1], 0, pts[i + 1][2]) - V(pts[i][1], 0, pts[i][2])).Magnitude
	total = total + (i < #pts - 1 and lengths[i] or 0)
end
local startY, run = (ground(22, 22) or 0) + 0.1, 0
for i = 1, #pts - 1 do
	local y1 = startY + (LOT - 0.05 - startY) * math.min(run / total, 1)
	run = run + lengths[i]
	local y2 = startY + (LOT - 0.05 - startY) * math.min(run / total, 1)
	local a, b = V(pts[i][1], y1, pts[i][2]), V(pts[i + 1][1], y2, pts[i + 1][2])
	local cf = CFrame.lookAt((a + b) / 2, b)
	Terrain:FillBlock(cf * CFrame.new(0, 8, 0), V(15, 16, (b - a).Magnitude + 2), M.Air)
	table.insert(pavement, add("DriveRamp", V(15, 10, (b - a).Magnitude + 4), cf * CFrame.new(0, -5, 0), asphalt, M.Asphalt, true))
end

-- Walkway down to the shop's front step
local foundation = workspace:FindFirstChild("ProShopBase") and workspace.ProShopBase:FindFirstChild("Foundation")
if foundation then
	local low = foundation.Position.Y + foundation.Size.Y / 2
	local a = L(3, 7).Position
	local b = L(-13, -3).Position
	b = V(b.X, low - 0.1, b.Z)
	local cf = CFrame.lookAt((a + b) / 2, b)
	Terrain:FillBlock(cf * CFrame.new(0, 6, 0), V(8, 12, (b - a).Magnitude), M.Air)
	add("Walkway", V(6, 2, (b - a).Magnitude + 1), cf * CFrame.new(0, -1, 0), curb, M.Concrete, true)

	-- Shorten the shop ramp so it stays out of the driving lane
	local old = workspace.ProShopBase:FindFirstChild("Ramp")
	if old then old:Destroy() end
	local site = CFrame.new(44.5, low, 78.4) * CFrame.Angles(0, math.rad(-73.7), 0)
	local top, bottom = (site * CFrame.new(-44.3, -0.5, 0)).Position, (site * CFrame.new(-53, 0, 0)).Position
	bottom = V(bottom.X, (ground(bottom.X, bottom.Z) or 0) - 0.4, bottom.Z)
	local ramp = add("Ramp", V(16, 1, (top - bottom).Magnitude + 1), CFrame.lookAt((top + bottom) / 2, bottom), rgb(125, 118, 105), M.Concrete, true)
	ramp.Parent = workspace.ProShopBase
end

-- Stall lines, wheel stops and arrows
local function mark(u, v, w, d)
	add("Line", V(w, 0.06, d), L(u, v, 0.03), white, M.SmoothPlastic)
end
for k = 0, 9 do mark(38 + k * 7.5, 8.5, 0.4, 13) end
for k = 0, 13 do mark(8 + k * 7.5, 41.5, 0.4, 13) end
mark(58, 48, 98, 0.4)
for k = 0, 8 do add("WheelStop", V(5, 0.6, 0.8), L(41.75 + k * 7.5, 2.8, 0.3), curb, M.Concrete, true) end
for k = 0, 12 do add("WheelStop", V(5, 0.6, 0.8), L(11.75 + k * 7.5, 47.2, 0.3), curb, M.Concrete, true) end
for _, a in {{44, 28, 1}, {80, 28, 1}, {62, 22, -1}, {98, 22, -1}} do
	mark(a[1], a[2], 5, 0.5)
	for _, s in {-1, 1} do
		add("Arrow", V(2.4, 0.06, 0.5), L(a[1] + a[3] * 1.8, a[2] + s * 0.8, 0.04) * CFrame.Angles(0, math.rad(40 * s * a[3]), 0), white, M.SmoothPlastic)
	end
end

-- Two accessible stalls nearest the shop
for k = 0, 1 do
	add("AccessibleStall", V(6.8, 0.06, 12), L(11.75 + k * 7.5, 41.5, 0.02), rgb(45, 95, 165), M.SmoothPlastic)
end

-- Curbs, with a gap for the driveway
local function edge(u, v, w, d)
	add("Curb", V(w, 0.8, d), L(u, v, 0.4), curb, M.Concrete, true)
end
edge(73.5, 0.5, 79, 1)
edge(58, 65.5, 112, 1)
edge(113.5, 33, 1, 64)
edge(2.5, 38, 1, 55)

-- Golf cart staging at the back
for k = 0, 7 do mark(30 + k * 6, 57, 0.3, 9) end
for k = 0, 4 do
	local c = L(33 + k * 6, 57, 0)
	add("CartBody", V(3.6, 1.2, 6.5), c * CFrame.new(0, 1.4, 0), rgb(235, 230, 215), M.SmoothPlastic, true)
	add("CartSeat", V(3.4, 1, 1.6), c * CFrame.new(0, 2.5, 0.6), rgb(75, 60, 45), M.Fabric, true)
	add("CartBack", V(3.4, 1.8, 0.4), c * CFrame.new(0, 3.4, 1.5), rgb(75, 60, 45), M.Fabric)
	add("CartRoof", V(3.8, 0.3, 5), c * CFrame.new(0, 6.2, 0.2), rgb(235, 230, 215), M.SmoothPlastic, true)
	for _, x in {-1.7, 1.7} do
		for _, z in {-2, 2.4} do
			add("CartPost", V(0.2, 4.4, 0.2), c * CFrame.new(x, 4, z), rgb(60, 60, 60), M.Metal)
			add("CartWheel", V(0.6, 1.6, 1.6), c * CFrame.new(x * 1.05, 0.8, z), rgb(25, 25, 25), M.Rubber, false, Enum.PartType.Cylinder)
		end
	end
end

-- Lights and sign
for _, s in {{36, 1.5}, {110, 1.5}, {4, 50}, {110, 50}} do
	add("LightPole", V(0.6, 20, 0.6), L(s[1], s[2], 10), rgb(70, 70, 72), M.Metal, true)
	local lamp = add("Lamp", V(3, 0.5, 1.5), L(s[1], s[2], 20), rgb(255, 235, 190), M.Neon)
	local light = Instance.new("PointLight")
	light.Range = 45
	light.Brightness = 0.8
	light.Color = rgb(255, 230, 180)
	light.Parent = lamp
end
add("SignPost", V(0.5, 7, 0.5), L(36, -1, 3.5), rgb(80, 60, 42), M.Wood)
local sign = add("ParkingSign", V(8, 3, 0.4), L(36, -1.4, 6), rgb(40, 75, 50), M.WoodPlanks)
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.Parent = sign
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "GOLFER PARKING"
label.TextScaled = true
label.TextColor3 = rgb(240, 230, 200)
label.Parent = gui

-- Car template: origin at ground level, facing -Z
local template = Instance.new("Model")
template.Name = "Car"
parent = template
local root = add("Root", V(1, 1, 1), CFrame.new(), white, M.SmoothPlastic)
root.Transparency = 1
root.CanQuery = false
root.CanTouch = false
template.PrimaryPart = root
add("Paint", V(4.4, 1.5, 11), CFrame.new(0, 1.65, 0), white, M.SmoothPlastic, true)
add("Paint", V(3.8, 0.25, 4.2), CFrame.new(0, 4.1, 0.9), white, M.SmoothPlastic, true)
add("Glass", V(3.9, 1.6, 5.2), CFrame.new(0, 3.2, 0.9), rgb(45, 55, 65), M.SmoothPlastic, true)
add("Bumper", V(4.5, 0.6, 0.5), CFrame.new(0, 1.2, -5.5), rgb(50, 50, 52), M.SmoothPlastic)
add("Bumper", V(4.5, 0.6, 0.5), CFrame.new(0, 1.2, 5.5), rgb(50, 50, 52), M.SmoothPlastic)
for _, x in {-1.6, 1.6} do
	add("Headlight", V(0.9, 0.5, 0.2), CFrame.new(x, 1.9, -5.5), rgb(255, 245, 210), M.Neon)
	add("Taillight", V(0.9, 0.5, 0.2), CFrame.new(x, 1.9, 5.5), rgb(200, 35, 35), M.Neon)
end
for _, x in {-2, 2} do
	for _, z in {-3.5, 3.5} do
		add("Wheel", V(0.8, 2, 2), CFrame.new(x, 1, z), rgb(25, 25, 25), M.Rubber, false, Enum.PartType.Cylinder)
	end
end
local COLORS = {rgb(170, 40, 45), rgb(40, 75, 130), rgb(225, 225, 220), rgb(50, 52, 56), rgb(150, 155, 160), rgb(45, 95, 70), rgb(200, 160, 70)}
local function paintCar(car, color)
	for _, p in car:GetDescendants() do
		if p.Name == "Paint" then p.Color = color end
	end
end

-- Cars that stay parked: {u, v, faces the top row}
for i, s in {{56.75, 8.5, true}, {86.75, 8.5, true}, {26.75, 41.5}, {41.75, 41.5}, {86.75, 41.5}, {101.75, 41.5}} do
	local car = template:Clone()
	car.Name = "ParkedCar"
	paintCar(car, COLORS[(i * 3) % #COLORS + 1])
	car:PivotTo(L(s[1], s[2], 0.05) * CFrame.Angles(0, s[3] and 0 or math.pi, 0))
	car.Parent = map
end
map.Parent = workspace

-- Build smooth routes for the moving cars
for _, p in pavement do
	rayParams:AddToFilter(p)
end
local function pairsOf(flat)
	local out = {}
	for i = 1, #flat, 2 do table.insert(out, {flat[i], flat[i + 1]}) end
	return out
end
local function lotPoints(list)
	local out = {}
	for _, p in list do
		local x, z = P(p[1], p[2])
		table.insert(out, {x, z})
	end
	return out
end
local function join(a, b)
	local out = {}
	for _, p in a do table.insert(out, p) end
	for _, p in b do table.insert(out, p) end
	return out
end
local function smooth(line)
	for _ = 1, 3 do
		local out = {line[1]}
		for i = 1, #line - 1 do
			local a, b = line[i], line[i + 1]
			table.insert(out, {a[1] * 0.75 + b[1] * 0.25, a[2] * 0.75 + b[2] * 0.25})
			table.insert(out, {a[1] * 0.25 + b[1] * 0.75, a[2] * 0.25 + b[2] * 0.75})
		end
		table.insert(out, line[#line])
		line = out
	end
	return line
end
local function route(line)
	line = smooth(line)
	local even, acc = {line[1]}, 0
	for i = 1, #line - 1 do
		local a, b = line[i], line[i + 1]
		local d = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local t = 4 - acc
		while d > 0 and t <= d do
			table.insert(even, {a[1] + (b[1] - a[1]) * t / d, a[2] + (b[2] - a[2]) * t / d})
			t = t + 4
		end
		acc = (acc + d) % 4
	end
	local last, final = even[#even], line[#line]
	if math.abs(last[1] - final[1]) + math.abs(last[2] - final[2]) > 0.3 then
		table.insert(even, final)
	end
	local ys = {}
	for i, p in even do
		ys[i] = ground(p[1], p[2]) or ys[i - 1] or 0
	end
	local text = {}
	for i, p in even do
		local sum, n = 0, 0
		for k = math.max(1, i - 2), math.min(#ys, i + 2) do
			sum = sum + ys[k]
			n = n + 1
		end
		table.insert(text, string.format("%.2f,%.2f,%.2f", p[1], sum / n + 0.1, p[2]))
	end
	return "{" .. table.concat(text, ",") .. "}"
end
local lines = {}
for i, s in {{49.25, 0}, {64.25, 1}, {79.25, 0}, {94.25, 0}, {49.25, 1}, {64.25, 0}, {79.25, 1}} do
	local u, row = s[1], s[2]
	local stop = row == 0 and 8.5 or 41.5
	local arrive = join(pairsOf(ARRIVE), lotPoints({{22, 26}, {u - 14, 28}, {u, row == 0 and 28 or 27}, {u, row == 0 and 20 or 30}, {u, stop}}))
	local back = lotPoints({{u, stop}, {u, row == 0 and 19 or 31}, {u, 22}, {u + 6, 22}, {u + 9, 22}})
	local leave = join(lotPoints({{u + 9, 22}, {u, 22}, {40, 22}}), pairsOf(LEAVE))
	table.insert(lines, "{" .. route(arrive) .. "," .. route(back) .. "," .. route(leave) .. "}")
end

local folder = Instance.new("Folder")
folder.Name = "TrafficCars"
template.Parent = folder
local routes = Instance.new("ModuleScript")
routes.Name = "Routes"
routes.Source = "return {\n" .. table.concat(lines, ",\n") .. "\n}"
routes.Parent = folder
folder.Parent = RS

-- Each player's game draws the cars, timed by the shared server clock so everyone sees the same thing
local script = Instance.new("LocalScript")
script.Name = "ArrivingCars"
script.Source = [==[
local RunService = game:GetService("RunService")
local folder = game:GetService("ReplicatedStorage"):WaitForChild("TrafficCars")
local routes = require(folder:WaitForChild("Routes"))
local template = folder:WaitForChild("Car")
template:WaitForChild("Root")

local GAP, PARK, REVERSE, SPEED = 24, 50, 7, 26
local CYCLE = #routes * GAP
local COLORS = {
	Color3.fromRGB(170, 40, 45), Color3.fromRGB(40, 75, 130), Color3.fromRGB(225, 225, 220),
	Color3.fromRGB(50, 52, 56), Color3.fromRGB(150, 155, 160), Color3.fromRGB(45, 95, 70), Color3.fromRGB(200, 160, 70),
}

local function load(flat)
	local points, dist = {}, {0}
	for i = 1, #flat, 3 do
		table.insert(points, Vector3.new(flat[i], flat[i + 1], flat[i + 2]))
	end
	for i = 2, #points do
		dist[i] = dist[i - 1] + (points[i] - points[i - 1]).Magnitude
	end
	return {points = points, dist = dist, length = dist[#dist]}
end

local function at(path, d)
	local points, dist = path.points, path.dist
	local low, high = 1, #points - 1
	while low < high do
		local mid = math.ceil((low + high) / 2)
		if dist[mid] <= d then low = mid else high = mid - 1 end
	end
	local t = (d - dist[low]) / math.max(dist[low + 1] - dist[low], 0.001)
	return points[low] + (points[low + 1] - points[low]) * t
end

local function place(path, d, direction)
	local front, rear = at(path, d + 3.5 * direction), at(path, d - 3.5 * direction)
	return CFrame.lookAt((front + rear) / 2, front + (front - rear))
end

local cars = {}
for i, r in routes do
	local model = template:Clone()
	local body = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Name == "Paint" then p.Color = COLORS[(i - 1) % #COLORS + 1] end
			if p.CanCollide then table.insert(body, p) end
		end
	end
	cars[i] = {model = model, body = body, solid = true, arrive = load(r[1]), back = load(r[2]), leave = load(r[3])}
end

RunService.RenderStepped:Connect(function()
	local now = workspace:GetServerTimeNow()
	for i, car in cars do
		local t = (now - (i - 1) * GAP) % CYCLE
		local arriveTime, leaveTime = car.arrive.length / SPEED, car.leave.length / SPEED
		local cf, parked
		if t < arriveTime then
			cf = place(car.arrive, car.arrive.length * (1 - (1 - t / arriveTime) ^ 1.4), 1)
		elseif t < arriveTime + PARK then
			cf = place(car.arrive, car.arrive.length, 1)
			parked = true
		elseif t < arriveTime + PARK + REVERSE then
			local q = (t - arriveTime - PARK) / REVERSE
			cf = place(car.back, car.back.length * q * q * (3 - 2 * q), -1)
		elseif t < arriveTime + PARK + REVERSE + leaveTime then
			cf = place(car.leave, car.leave.length * ((t - arriveTime - PARK - REVERSE) / leaveTime) ^ 1.4, 1)
		end
		if cf then
			car.model:PivotTo(cf)
			if not car.model.Parent then car.model.Parent = workspace end
		elseif car.model.Parent then
			car.model.Parent = nil
		end
		-- Only parked cars are solid, so moving ones can't shove players
		local solid = parked == true
		if solid ~= car.solid then
			car.solid = solid
			for _, p in car.body do p.CanCollide = solid end
		end
	end
end)
]==]
script.Parent = SPS
print("Parking lot and traffic ready")
