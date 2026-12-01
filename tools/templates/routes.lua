-- Builds one golfer's whole visit. The same kind and seed always gives the same visit.
local Routes = {}
local SPEED = 14

local lot = CFrame.fromMatrix(Vector3.new(70, 0, 35), Vector3.new(0.9718, 0, -0.2361), Vector3.new(0, 1, 0), Vector3.new(0.2361, 0, 0.9718))
local site = CFrame.new(44.5, 0, 78.4) * CFrame.Angles(0, math.rad(-73.7), 0)
local function L(u, v) local p = (lot * CFrame.new(u, 0, v)).Position return {p.X, p.Z} end
local function S(x, z) local p = (site * CFrame.new(x, 0, z)).Position return {p.X, p.Z} end

local HOLES = {
@HOLES@
}
local ARRIVE = {L(90, 50), L(6, 50), L(5, 10), L(-13, -3), S(-37, 0)}
local COUNTER = S(11, 0)
local BEHIND_COUNTER = S(23, 0)
local OUT = {S(-26, 2), S(-38, 3)}
local TO_MACHINE = {S(-38, 33), S(30, 36), {10, 121}}
local MACHINE = {4, 121}
local FROM_RANGE = {{10, 139}, S(30, 36), S(-38, 33), S(-38, 3)}
local TO_FIRST = {L(-13, -3), L(5, 10), L(5, 63), L(116, 63)}
local TO_NINTH = {{22, 14}, {-52, 38}, {-78, 44}, {-140, 20}, {-204, 3}, {-270, -34}, {-329, -50}}
local HOME = {L(90, -8), L(32, -5), L(28, 6), L(12, 30), L(6, 50), L(90, 50)}
local SHOP_TO_LOT = {L(-13, -3), L(5, 10), L(6, 50), L(90, 50)}

function Routes.build(kind, seed)
	local rng = Random.new(seed)
	local segments, t, at = {}, 0, ARRIVE[1]
	local ball, payTime, bucket = nil, 0, nil

	local function walk(p)
		local d = math.sqrt((p[1] - at[1]) ^ 2 + (p[2] - at[2]) ^ 2)
		if d > 0.05 then
			table.insert(segments, {action = "walk", t0 = t, t1 = t + d / SPEED, a = at, b = p, ball = ball, bucket = bucket})
			t = t + d / SPEED
			at = p
		end
	end
	local function walkAll(list)
		for _, p in list do walk(p) end
	end
	local function wait(action, seconds, look, ballTo)
		table.insert(segments, {action = action, t0 = t, t1 = t + seconds, a = at, b = at, look = look, ballTo = ballTo, ball = ball, bucket = bucket})
		t = t + seconds
		ball = ballTo
	end

	walkAll(ARRIVE)
	walk(COUNTER)
	payTime = t + 1.5
	wait("pay", 3, BEHIND_COUNTER)
	walkAll(OUT)

	local function playHole(h)
		local points = h
		local side = rng:NextNumber(-3, 3)
		walk({points[1][1] + side, points[1][2]})
		for i = 2, #points do
			local goal = points[i]
			local last = i == #points
			local d = math.sqrt((goal[1] - at[1]) ^ 2 + (goal[2] - at[2]) ^ 2)
			local shots = math.max(1, math.ceil(d / 190))
			local from = at
			for s = 1, shots do
				local f = s / shots
				local spread = last and s == shots and 5 or 9
				local to = {
					from[1] + (goal[1] - from[1]) * f + rng:NextNumber(-spread, spread),
					from[2] + (goal[2] - from[2]) * f + rng:NextNumber(-spread, spread),
				}
				wait("swing", 4, to, to)
				walk(to)
			end
		end
		wait("putt", 3, points[#points], points[#points])
		walk(points[#points])
		ball = nil
		wait("idle", 1, {at[1] + 1, at[2]}, nil)
	end

	if kind == "range" then
		walkAll(TO_MACHINE)
		bucket = "fill"
		wait("machine", 6, MACHINE)
		bucket = "carry"
		walk({10, 139})
		local bay = rng:NextInteger(0, 7) / 7
		walk({-4 + 96 * bay, 146 - 34 * bay})
		bucket = "ground"
		for _ = 1, rng:NextInteger(10, 16) do
			local target = {at[1] + rng:NextNumber(30, 90), at[2] + rng:NextNumber(110, 260)}
			wait("swing", 4, target, target)
			ball = nil
		end
		bucket = nil
		walkAll(FROM_RANGE)
		walkAll(SHOP_TO_LOT)
	else
		if kind == "full" then
			walkAll(TO_FIRST)
			for _, h in HOLES do playHole(h) end
		else
			walkAll(TO_NINTH)
			playHole(HOLES[9])
		end
		walkAll(HOME)
	end
	return {segments = segments, payTime = payTime, total = t, bob = rng:NextNumber(0, 6)}
end

return Routes
