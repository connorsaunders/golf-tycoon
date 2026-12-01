local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local folder = RS:WaitForChild("GolfGame")
local active = folder:WaitForChild("Active")
local Routes = require(folder:WaitForChild("Routes"))

-- Easy numbers to change
local START_CASH = 0
local COURSE_RATING = 1 -- 1 (run down) to 7 (world class)
local FEE_BASE, FEE_PER_STAR = 5, 5
local RANGE_SHARE = 0.5 -- range golfers pay half price
local RANGE_CHANCE = 0.4 -- how many golfers come for the range
local SECONDS_BETWEEN = {60, 42, 30, 21, 14, 9, 5} -- one per star
local FULL_ROUND_CHANCE = 0.25 -- play all nine; everyone else plays only hole 9
local ALREADY_PLAYING = 1 -- golfers here when the server starts
local BUSY, MAX_GOLFERS = 28, 50

-- Anything that improves the course later only has to raise this attribute
local rating, fee, gap
local function readRating()
	local value = workspace:GetAttribute("CourseRating")
	rating = math.clamp(math.floor(type(value) == "number" and value == value and value or 1), 1, #SECONDS_BETWEEN)
	fee = FEE_BASE + FEE_PER_STAR * rating
	gap = SECONDS_BETWEEN[rating]
	workspace:SetAttribute("GreenFee", fee)
	workspace:SetAttribute("GolferEvery", gap)
end
workspace:SetAttribute("CourseRating", COURSE_RATING)
readRating()
workspace:GetAttributeChangedSignal("CourseRating"):Connect(readRating)

-- Money
local function setupPlayer(player)
	if player:FindFirstChild("leaderstats") then return end
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = START_CASH
	cash.Parent = stats
	stats.Parent = player
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do setupPlayer(player) end
local function payEveryone(amount)
	for _, player in Players:GetPlayers() do
		local stats = player:FindFirstChild("leaderstats")
		local cash = stats and stats:FindFirstChild("Cash")
		if cash then cash.Value += amount end
	end
end

-- Golfers
local rng = Random.new()
local function sendGolfer(alreadyHere)
	local roll = rng:NextNumber()
	local kind = roll < RANGE_CHANCE and "range" or roll < RANGE_CHANCE + FULL_ROUND_CHANCE and "full" or "nine"
	-- When it gets busy, new golfers play a short round so nobody is turned away
	if not alreadyHere and #active:GetChildren() >= BUSY and kind == "full" then kind = "nine" end
	local seed = rng:NextInteger(1, 1000000)
	local visit = Routes.build(kind, seed)
	local elapsed = 0
	if alreadyHere then
		-- Part way through a round, and already paid
		elapsed = rng:NextNumber(visit.payTime + 5, visit.total * 0.9)
	end
	local golfer = Instance.new("Configuration")
	golfer.Name = "Golfer"
	golfer:SetAttribute("Kind", kind)
	golfer:SetAttribute("Seed", seed)
	golfer:SetAttribute("Start", workspace:GetServerTimeNow() - elapsed)
	golfer.Parent = active
	if not alreadyHere then
		task.delay(visit.payTime, function()
			local paid = kind == "range" and math.ceil(fee * RANGE_SHARE) or fee
			golfer:SetAttribute("Paid", paid)
			payEveryone(paid)
		end)
	end
	task.delay(visit.total - elapsed, function()
		golfer:Destroy()
	end)
end

for _ = 1, ALREADY_PLAYING do sendGolfer(true) end
while true do
	if #active:GetChildren() < MAX_GOLFERS then sendGolfer(false) end
	task.wait(gap)
end
