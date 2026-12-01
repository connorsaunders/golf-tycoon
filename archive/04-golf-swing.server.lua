-- Script in ServerScriptService. Needs Workspace parts GolfBall and Hole. Prototype: one shared ball, flat ground.
local RunService = game:GetService("RunService")
local hitBall = game:GetService("ReplicatedStorage"):WaitForChild("HitBall")
local ball = workspace:WaitForChild("GolfBall")
local hole = workspace:WaitForChild("Hole")

local MAX_SPEED = 60
local SLOWDOWN = 0.8
local start = ball.CFrame
local strokes = 0
ball:SetNetworkOwner(nil)

local function resetBall()
	ball.AssemblyLinearVelocity = Vector3.zero
	ball.AssemblyAngularVelocity = Vector3.zero
	ball.CFrame = start
	strokes = 0
end

hitBall.OnServerEvent:Connect(function(player, direction, power)
	if typeof(direction) ~= "Vector3" or type(power) ~= "number" or power ~= power then return end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - ball.Position).Magnitude > 15 then return end
	if ball.AssemblyLinearVelocity.Magnitude > 1 then return end

	local flat = Vector3.new(direction.X, 0, direction.Z)
	if not (flat.Magnitude > 0.01 and flat.Magnitude < 2) then return end
	strokes += 1
	ball:ApplyImpulse(flat.Unit * math.clamp(power, 0, 1) * MAX_SPEED * ball.AssemblyMass)
end)

RunService.Heartbeat:Connect(function(dt)
	if ball.Position.Y < -50 then resetBall() return end
	local velocity = ball.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local slow = if speed < 0.5 then 0 else math.exp(-SLOWDOWN * dt)
	ball.AssemblyLinearVelocity = Vector3.new(velocity.X * slow, velocity.Y, velocity.Z * slow)
	ball.AssemblyAngularVelocity *= slow

	local offset = ball.Position - hole.Position
	if Vector3.new(offset.X, 0, offset.Z).Magnitude < 2 and math.abs(offset.Y) < 3 and speed < 25 then
		print("In the hole! Strokes: " .. strokes)
		resetBall()
	end
end)
