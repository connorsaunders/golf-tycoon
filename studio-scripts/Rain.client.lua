-- LocalScript named Rain, in StarterPlayer > StarterPlayerScripts. Includes the no-rain-indoors change.
local RunService = game:GetService("RunService")

local cloud = Instance.new("Part")
cloud.Name = "RainCloud"
cloud.Size = Vector3.new(90, 1, 90)
cloud.Transparency = 1
cloud.Anchored = true
cloud.CanCollide = false
cloud.CanTouch = false
cloud.CanQuery = false

local rain = Instance.new("ParticleEmitter")
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
rain.Rate = 400
rain.Speed = NumberRange.new(75, 85)
rain.Lifetime = NumberRange.new(0.8)
rain.Size = NumberSequence.new(0.4)
rain.Squash = NumberSequence.new(2)
rain.Transparency = NumberSequence.new(0.4)
rain.Color = ColorSequence.new(Color3.fromRGB(190, 205, 220))
rain.Parent = cloud
cloud.Parent = workspace

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if camera then
		cloud.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 35, 0))
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { game:GetService("Players").LocalPlayer.Character }
		rain.Enabled = workspace:Raycast(camera.CFrame.Position, Vector3.new(0, 60, 0), params) == nil
	end
end)
