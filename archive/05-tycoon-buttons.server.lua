-- Script in ServerScriptService. Passive income and buy buttons. REPLACED by build/06-golfers.lua; do not run both.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local buttons = workspace:WaitForChild("Buttons")
local unlocks = ServerStorage:WaitForChild("Unlocks")

local STARTING_CASH = 500
local BASE_INCOME = 1
local income = {}

local function setupPlayer(player)
	if income[player] then return end
	income[player] = BASE_INCOME

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = STARTING_CASH
	cash.Parent = leaderstats
	leaderstats.Parent = player
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do
	setupPlayer(player)
end
Players.PlayerRemoving:Connect(function(player)
	income[player] = nil
end)

for _, button in buttons:GetChildren() do
	if not button:IsA("BasePart") then continue end
	local bought = false
	button.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if bought or not player or not income[player] then return end

		local item = unlocks:FindFirstChild(button:GetAttribute("Unlocks") or "")
		local cost = button:GetAttribute("Cost")
		if not item or not cost then
			warn(button.Name .. " is missing its Cost or a matching unlock")
			return
		end

		local cash = player.leaderstats.Cash
		if cash.Value < cost then return end
		bought = true
		cash.Value -= cost
		income[player] += button:GetAttribute("Income") or 0

		local oldName = button:GetAttribute("Replaces")
		local oldVersion = oldName and workspace:FindFirstChild(oldName)
		if oldVersion then
			oldVersion:Destroy()
		end
		item:Clone().Parent = workspace
		button:Destroy()
	end)
end

while task.wait(1) do
	for player, amount in income do
		player.leaderstats.Cash.Value += amount
	end
end
