-- LocalScript in StarterPlayerScripts. Hold and release F. Needs RemoteEvent ReplicatedStorage.HitBall.
local UserInputService = game:GetService("UserInputService")
local hitBall = game:GetService("ReplicatedStorage"):WaitForChild("HitBall")
local startedAt = nil

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F then
		startedAt = os.clock()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.F and startedAt then
		local power = math.clamp((os.clock() - startedAt) / 1.5, 0, 1)
		startedAt = nil
		hitBall:FireServer(workspace.CurrentCamera.CFrame.LookVector, power)
	end
end)
