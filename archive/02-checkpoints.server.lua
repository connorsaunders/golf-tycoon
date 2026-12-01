-- Script in ServerScriptService. Early obby experiment.
local Players = game:GetService("Players")
local checkpoints = workspace:WaitForChild("Checkpoints")

local savedPositions = {}

for _, checkpoint in checkpoints:GetChildren() do
	if checkpoint:IsA("BasePart") then
		checkpoint.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			local humanoid = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
			if player and humanoid and humanoid.Health > 0 then
				savedPositions[player] = checkpoint.Position + Vector3.new(0, 5, 0)
			end
		end)
	end
end

local function onPlayerAdded(player)
	player.CharacterAdded:Connect(function(character)
		local position = savedPositions[player]
		if position then
			task.wait(0.1)
			character:PivotTo(CFrame.new(position))
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	savedPositions[player] = nil
end)
