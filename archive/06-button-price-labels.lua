-- COMMAND BAR. Price labels for the old buy buttons.
local names = { ProShop = "Restore Pro Shop", Hole1 = "Fix Hole 1", CleanLot = "Clear Trash" }

for _, button in workspace.Buttons:GetChildren() do
	if not button:IsA("BasePart") then continue end
	local old = button:FindFirstChild("PriceLabel")
	if old then old:Destroy() end

	local gui = Instance.new("BillboardGui")
	gui.Name = "PriceLabel"
	gui.Size = UDim2.fromScale(10, 3)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.MaxDistance = 100

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextScaled = true
	local unlock = button:GetAttribute("Unlocks") or button.Name
	label.Text = (names[unlock] or unlock) .. "\n$" .. (button:GetAttribute("Cost") or 0)
	label.Parent = gui
	gui.Parent = button
end
