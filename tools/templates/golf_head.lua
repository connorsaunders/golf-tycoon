-- Golf shop attendant, golfers and money (no upgrade buttons).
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

for _, spot in {{RS, "GolfGame"}, {SSS, "GolfTycoon"}, {SPS, "GolfersClient"}, {workspace, "GolfShopAttendant"}, {workspace, "UpgradePad"}, {workspace, "BallMachine"}} do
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

-- Range ball machine
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = {workspace.Terrain}
local hit = workspace:Raycast(V(5, 300, 121), V(0, -700, 0), rayParams)
assert(hit, "Run the hills script first")
local machine = Instance.new("Model")
machine.Name = "BallMachine"
local spot = CFrame.new(4, hit.Position.Y, 121) * CFrame.Angles(0, math.rad(-90), 0) -- front faces the golfers
add(machine, "Slab", V(8, 3, 8), spot * CFrame.new(0, -1.4, -2), rgb(125, 118, 105), M.Concrete).CanCollide = true
local body = add(machine, "Body", V(4, 6.5, 3.5), spot * CFrame.new(0, 3.35, 0), rgb(40, 90, 60), M.Metal)
body.CanCollide = true
add(machine, "Top", V(4.3, 0.4, 3.8), spot * CFrame.new(0, 6.8, 0), rgb(60, 62, 65), M.Metal)
add(machine, "Window", V(2.8, 1.4, 0.15), spot * CFrame.new(0, 4.2, -1.78), rgb(225, 225, 220), M.Glass)
add(machine, "Chute", V(1.4, 0.4, 1.2), spot * CFrame.new(0, 2.5, -2.2) * CFrame.Angles(math.rad(-20), 0, 0), rgb(150, 150, 155), M.Metal)
add(machine, "Button", V(0.4, 0.4, 0.2), spot * CFrame.new(1.5, 3, -1.8), rgb(90, 255, 110), M.Neon)
add(machine, "Rack", V(2, 0.2, 1.4), spot * CFrame.new(3.4, 1.2, -0.4), rgb(70, 70, 74), M.Metal)
for k = 0, 2 do
	add(machine, "Bucket", V(1, 1.1, 1), spot * CFrame.new(3.4, 1.85 + k * 0.6, -0.4), rgb(230, 190, 60), M.SmoothPlastic)
end
local machineSign = add(machine, "Sign", V(3.8, 1.1, 0.2), spot * CFrame.new(0, 5.7, -1.8), rgb(25, 60, 40), M.SmoothPlastic)
local signGui = Instance.new("SurfaceGui")
signGui.Face = Enum.NormalId.Front
signGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
signGui.Parent = machineSign
local signText = label:Clone()
signText.Text = "RANGE BALLS"
signText.Parent = signGui
machine.Parent = workspace

-- Match the car traffic to the course rating, and start with two parked cars
local carScript = SPS:FindFirstChild("ArrivingCars")
if carScript and not carScript.Source:find("CourseRating", 1, true) then
	local from, to = carScript.Source:find("\t\tif cf then", 1, true)
	if from then
		carScript.Source = carScript.Source:sub(1, from - 1) .. '\t\tif cf and i <= (workspace:GetAttribute("CourseRating") or 1) then' .. carScript.Source:sub(to + 1)
	else
		warn("Could not reduce the car traffic")
	end
end
local kept = 0
for _, car in workspace.CarPark:GetChildren() do
	if car.Name == "ParkedCar" then
		kept += 1
		if kept > 2 then car:Destroy() end
	end
end

-- Shared game folder
local game_ = Instance.new("Folder")
game_.Name = "GolfGame"
local active = Instance.new("Folder")
active.Name = "Active"
active.Parent = game_

local routes = Instance.new("ModuleScript")
routes.Name = "Routes"
routes.Source = [==[
@ROUTES@
]==]
routes.Parent = game_
game_.Parent = RS

local server = Instance.new("Script")
server.Name = "GolfTycoon"
server.Source = [==[
@SERVER@
]==]
server.Parent = SSS

local client = Instance.new("LocalScript")
client.Name = "GolfersClient"
client.Source = [==[
@CLIENT@
]==]
client.Parent = SPS

print("Attendant, golfers and money ready")
