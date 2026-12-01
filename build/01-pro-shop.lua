-- COMMAND BAR, game stopped. Builds both pro shop versions and a buy button. Run ONCE (a second run makes duplicates).
local ServerStorage = game:GetService("ServerStorage")

local function getFolder(parent, name)
	local folder = parent:FindFirstChild(name)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

local pieces = {
	{"Floor", 30,0.4,24, 50,0.2,-10},
	{"BackWall", 1,12,24, 64.5,6.4,-10},
	{"SideWall1", 28,12,1, 50,6.4,-21.5},
	{"SideWall2", 28,12,1, 50,6.4,1.5},
	{"FrontLeft", 1,12,9, 35.5,6.4,-17.5},
	{"FrontRight", 1,12,9, 35.5,6.4,-2.5},
	{"AboveDoor", 1,3,6, 35.5,10.9,-10},
	{"Roof", 34,1,28, 50,12.9,-10},
	{"ShopSign", 0.5,2.5,14, 34.75,11,-10},
	{"Counter", 3,4,12, 59,2.4,-10},
}

local function buildShop(name, wall, roof, trim, material, parent)
	local model = Instance.new("Model")
	model.Name = name
	for _, p in pieces do
		local part = Instance.new("Part")
		part.Name = p[1]
		part.Size = Vector3.new(p[2], p[3], p[4])
		part.Position = Vector3.new(p[5], p[6], p[7])
		part.Anchored = true
		part.Material = material
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Color = wall
		if p[1] == "Roof" then part.Color = roof end
		if p[1] == "Floor" or p[1] == "Counter" or p[1] == "ShopSign" then part.Color = trim end
		if p[1] == "ShopSign" then
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Left
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.Parent = part
			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.Text = "PRO SHOP"
			label.TextScaled = true
			label.TextColor3 = Color3.fromRGB(240, 230, 200)
			label.Parent = gui
		end
		part.Parent = model
	end
	model.Parent = parent
end

buildShop("ProShop_Old", Color3.fromRGB(120,110,90), Color3.fromRGB(80,65,55), Color3.fromRGB(85,70,50), Enum.Material.WoodPlanks, workspace)
buildShop("ProShop", Color3.fromRGB(245,245,240), Color3.fromRGB(25,75,45), Color3.fromRGB(110,75,45), Enum.Material.SmoothPlastic, getFolder(ServerStorage, "Unlocks"))

local button = Instance.new("Part")
button.Name = "BuyProShop"
button.Size = Vector3.new(6, 0.5, 6)
button.Position = Vector3.new(28, 0.25, -10)
button.Anchored = true
button.Color = Color3.fromRGB(80, 200, 100)
button:SetAttribute("Cost", 200)
button:SetAttribute("Income", 10)
button:SetAttribute("Unlocks", "ProShop")
button:SetAttribute("Replaces", "ProShop_Old")
button.Parent = getFolder(workspace, "Buttons")
