-- Run-down 9-hole course map. Paste into the Studio Command Bar while the game is stopped.
-- Layout data: (c) OpenStreetMap contributors, ODbL (openstreetmap.org/copyright). Trees, hole 5's fairway and details are original.
local FAIRWAYS = {{{292,222,297,220,305,220,313,223,321,228,397,363,406,387,402,407,397,411,382,413,373,412,363,403,345,376,280,247,278,241,282,226}},{{-244,20,-222,62,-224,73,-242,90,-252,91,-256,86,-280,43,-291,35,-295,29,-296,21,-292,12,-283,4,-273,0,-257,6},{-281,11,-273,8,-260,10,-251,20,-248,32,-249,42,-256,49,-270,50,-286,28,-287,18}},{{-141,-23,-125,-25,-123,-23,-122,-18,-125,-14,-142,-11,-156,-4,-171,-1,-178,-2,-183,-7,-187,-15,-189,-26,-187,-34,-184,-39,-171,-42,-165,-40,-154,-29},{-164,-4,-145,-12,-144,-17,-148,-24,-156,-27,-165,-36,-174,-37,-184,-32,-185,-23,-184,-13,-177,-5,-171,-4}},{{-85,-117,-66,-120,-32,-120,-4,-115,25,-103,50,-84,91,-57,97,-59,106,-56,115,-44,115,-27,121,-21,129,-19,140,-22,153,-38,152,-55,136,-76,80,-117,31,-146,7,-158,-23,-164,-55,-161,-87,-154,-106,-136,-105,-127,-97,-119},{128,-22,138,-27,149,-39,149,-54,137,-62,123,-61,116,-50,119,-31}},{{354,617,359,616,397,569,407,548,410,536,414,532,428,528,447,515,457,511,486,505,490,499,483,477,470,460,455,461,437,472,420,487,326,598,325,603,327,608,332,613,347,619},{403,536,427,522,428,516,425,507,418,502,409,503,392,521,390,529,392,534,395,537}},{{295,687,304,686,311,683,324,671,335,657,343,654,357,659,360,665,355,672,343,676,338,684,331,706,315,707,300,717,291,717,283,710,281,701,285,691},{291,693,315,687,324,679,331,681,333,686,328,702,323,704,315,705,309,707,301,714,297,714,289,712,286,706,286,699}},{{193,816,200,806,226,795,243,797,192,863,189,886,179,904,166,910,154,910,145,905,141,899,140,888,151,870,164,866,174,868,181,865,184,857,176,851,178,842},{158,872,167,873,179,875,182,880,181,894,167,906,157,908,147,903,143,896,145,885,150,876}},{{-93,677,-103,689,-116,691,-146,703,-149,707,-149,717,-139,723,-111,729,-98,725,-80,715,-66,711,-58,706,-52,700,-50,691,-52,682,-58,674,-71,670,-82,671},{-92,680,-83,676,-71,675,-57,683,-56,695,-64,704,-84,709,-92,706,-96,699,-98,690}},{{-76,441,-71,438,-67,431,-69,420,-85,387,-91,370,-97,362,-106,358,-116,359,-123,364,-126,372,-126,380,-112,410,-107,428,-95,445,-82,444},{-110,365,-105,365,-97,370,-90,387,-91,396,-95,404,-108,406,-114,396,-120,379,-119,369}},{{97,696,-58,841,-151,802,-245,739,-261,765,-165,828,-46,869,117,718}}}
local GREENS = {{{465,553,476,534,485,531,495,533,502,541,503,551,494,567,484,573,475,573,468,568,465,562}},{{291,693,298,691,306,690,315,687,319,683,324,679,331,681,333,686,328,702,323,704,315,705,309,707,301,714,297,714,289,712,286,706,286,699}},{{158,872,167,873,179,875,182,880,181,894,167,906,157,908,147,903,143,896,145,885,150,876}},{{403,536,427,522,428,516,425,507,418,502,409,503,392,521,390,529,392,534,395,537}},{{-243,768,-238,766,-237,759,-239,745,-246,737,-264,725,-270,726,-274,730,-277,737,-278,742,-277,749,-273,756,-253,767}},{{-92,680,-83,676,-71,675,-57,683,-56,695,-64,704,-84,709,-92,706,-96,699,-98,690}},{{-110,365,-105,365,-97,370,-90,387,-91,396,-95,404,-108,406,-114,396,-120,379,-119,369}},{{-281,11,-273,8,-260,10,-251,20,-248,32,-249,42,-256,49,-270,50,-286,28,-287,18}},{{128,-22,138,-27,149,-39,149,-54,137,-62,123,-61,116,-50,119,-31}},{{-164,-4,-150,-9,-145,-12,-144,-17,-148,-24,-156,-27,-165,-36,-174,-37,-184,-32,-185,-23,-184,-13,-177,-5,-171,-4}}}
local TEES = {{{249,144,268,138,262,117,242,122}},{{254,165,265,162,273,187,261,190}},{{488,609,510,589,514,596,493,614,489,613}},{{254,764,281,737,288,739,291,745,266,773,257,771}},{{156,769,182,742,186,741,192,746,194,752,169,780,161,779,156,776}},{{252,563,252,568,259,572,279,557,276,548,269,549,254,560}},{{157,677,165,686,154,695,146,685}},{{-319,674,-288,680,-284,683,-285,687,-287,691,-291,692,-319,690,-323,685,-324,680}},{{21,609,26,612,32,631,25,635,13,615}},{{-31,609,-24,614,-18,611,-17,605,-29,578,-40,578,-41,586}},{{-194,250,-187,245,-183,238,-193,218,-201,217,-208,223,-204,240}},{{-258,-116,-243,-116,-240,-112,-243,-107,-255,-104,-260,-110}},{{-362,-75,-338,-83,-330,-82,-328,-75,-356,-64,-366,-68}},{{-148,223,-147,217,-142,212,-133,210,-125,213,-108,254,-111,260,-116,265,-123,265,-129,259}}}
local BUNKERS = {{{500,566,507,558,511,558,513,562,511,571,505,576,497,575}},{{304,715,315,709,319,708,319,711,310,721,305,720}},{{163,859,167,855,176,851,184,857,181,865,174,868,164,866,162,862}},{{416,548,420,547,424,541,425,537,424,533,419,531,411,536,410,541,411,546}},{{-256,772,-251,777,-242,779,-238,782,-241,788,-247,788,-263,779,-263,776,-262,773,-259,772}},{{-83,718,-73,714,-65,718,-63,724,-63,729,-66,734,-75,738,-81,737,-86,732,-88,728,-88,724}},{{-121,390,-118,394,-116,403,-112,410,-114,413,-118,413,-130,393,-128,390,-125,388}},{{-286,39,-280,44,-277,53,-274,59,-276,67,-281,71,-290,64,-295,57,-296,48,-294,43,-290,39}},{{103,-31,109,-31,114,-35,115,-44,106,-56,97,-59,91,-57,89,-42,95,-36}},{{-154,-48,-151,-52,-139,-52,-129,-45,-130,-36,-138,-32,-150,-35,-156,-42,-157,-46}}}
local RANGE = {{{-87,243,-9,160,35,138,99,120,144,117,222,120,224,124,311,459,312,481,164,560,107,569,0,300,-28,312}}}
local MINI = {{{-49,71,8,53,30,119,-27,150}}}
local PARKING = {{{70,35,89,101,199,95,198,65,177,9}}}
local SHELTER = {{{-6,154,34,134,97,118,140,115,140,99,93,102,30,119,-12,142}}}
local POND = {{{127,838,115,840,106,845,94,833,77,821,55,822,51,838,42,854,36,858,28,860,18,845,20,822,31,803,67,800,78,795,121,801,137,808,146,804,151,797,157,796,166,798,168,803,162,821,152,833,142,839}}}
local PATHS = {{160,667,187,650,239,599,264,578,302,554,354,529,376,524,307,608,285,625,189,702},{178,793,158,838,141,852,128,859,126,855,128,849,132,844,154,841},{-258,792,-290,762,-299,726,-295,703,-236,681,-187,678,-118,688,-102,683,-74,648},{39,593,5,563,-59,377,-95,321,-162,232,-176,173,-178,79,-211,62,-235,5,-238,-11},{-353,-47,-344,-60,-298,-70,-138,-142,-106,-153},{318,732,327,729,476,625,485,609,494,598,516,578,521,571,522,564,502,522},{224,775,241,767,251,752,267,739,287,727,306,727},{183,708,164,739,160,751,148,762,144,771,153,781,166,786,173,793,183,794,202,779,216,776},{20,796,151,675},{495,508,492,497}}
local BRIDGES = {{306,727,318,732},{216,776,224,775},{189,702,183,708},{151,675,160,667},{502,522,495,508}}
local STREAM = {{224,790,221,781,219,749,212,730,202,719,189,709,135,651,138,642,206,584,325,502}}
local ROADS = {{10,{93,32,82,22,64,16,43,15,-52,46,-78,51,-140,27,-204,10,-242,-14,-270,-27,-329,-43,-403,-59,-435,-69}},{22,{-29,-283,248,-429}},{22,{195,-428,121,-389}},{22,{-559,-4,-548,-10}},{22,{-435,-69,-144,-222}},{22,{-463,-82,-555,-34}},{22,{121,-389,19,-335}},{22,{-364,-134,-463,-82}},{22,{-548,-10,-435,-69}},{22,{-165,-238,-364,-134}},{22,{-47,-301,-165,-238}},{22,{19,-335,-33,-308}},{22,{-144,-222,-29,-283}},{22,{-33,-308,-47,-301}},{10,{93,32,101,43,166,32,179,39,187,62,188,79,99,84,93,84,83,46,101,43}},{10,{-380,-53,-314,76,-268,125,-263,141,-253,228,-257,250,-333,460,-342,526,-360,569,-364,587,-365,611,-362,636,-353,660,-318,725,-309,783,-245,852,-199,886,-161,898,-133,904,-81,894}},{10,{-78,51,-88,79,-75,107,-76,148}}}
local HOLES = {{1,4,290,{255,131,483,554},483,553},{2,3,150,{500,604,319,691},309,697},{3,3,118,{270,760,161,890},161,888},{4,3,208,{175,761,402,527},408,521},{5,5,418,{266,559,-52,855,-158,815,-253,752},-259,747},{6,3,150,{-307,684,-73,694},-79,692},{7,3,159,{23,622,-104,380},-105,384},{8,3,123,{-196,233,-254,35},-266,27},{9,4,310,{-347,-73,-100,-132,-9,-139,135,-44},132,-43}}
local TREES = {-69,-207,67,-174,119,2,-503,472,-484,-100,389,456,-507,574,-196,-154,-9,-234,-504,-186,53,-296,-527,-381,-36,720,43,600,-476,972,90,-203,63,-208,-525,832,-536,953,-89,790,33,-221,-452,990,59,-266,-466,789,-526,674,-513,-210,-73,-229,24,-258,322,430,-473,945,-153,772,129,-109,-432,896,221,539,-42,786,-406,816,-504,749,156,589,162,-41,77,681,-482,537,-486,449,-434,397,-437,809,-472,399,-375,862,-485,346,83,541,43,623,-32,-194,366,490,-544,-109,-198,734,-529,-178,-493,408,-532,749,-124,-168,34,664,-541,912,15,693,-444,441,-140,-187,103,-251,-9,677,350,458,-507,520,0,725,-409,841,57,544,132,622,-460,879,-161,-160,153,-74,117,-165,-517,856,-495,855,-509,612,-539,-355,383,432,-157,734,356,417,-415,915,-371,904,-516,982,90,-232,-445,950,-518,496,-98,-160,8,763,-520,553,-543,541,260,519,-446,924,-116,742,-530,-242,-365,834,125,652,-491,784,-399,877,63,660,-534,-414,43,687,158,-15,-118,805,-506,941,-45,763,-80,765,-438,834,65,500,-352,865,-463,470,-257,721,-381,926,-437,366,-540,361,-538,609,101,-140,-532,638,-507,-120,-529,712,80,-276,167,566,28,724,200,552,109,-191,-480,807,-440,867,90,644,-510,899,102,625,-527,315,145,5,74,564,-523,777,-472,498,-542,808,-116,-190,-482,891,-472,846,94,-173,410,464,389,505,-224,736,-93,-210,332,473,-130,773,-173,750,345,502,70,619,-525,-149,-474,430,190,-5,22,567,-535,-67,-469,327,-412,945,-492,-160,127,592,-415,382,-22,799,-523,590,-49,815,1,-211,192,-29,312,493,-527,-92,-502,373,-494,322,-542,571,-457,416,315,406,-14,-262,142,572,-512,345,94,602,-27,742,40,-199,-486,-136,-49,-180,113,-226,244,546,176,-68,-538,987,-46,-249,136,-152,50,714,100,568,-497,917,-82,-177,-497,828,-47,-224,445,387,-205,82,-9,-103,405,600,-147,856,-75,508,-89,646,424,603,-29,-97,-192,-69,439,671,190,913,316,670,-81,-85,253,190,331,649,241,743,-130,426,-126,877,300,145,261,827,268,235,61,593,-97,733,265,625,-234,821,282,581,431,372,-57,548,57,-51,-125,654,455,680,32,-160,-246,187,444,554,-229,717,79,-135,245,842,-28,423,433,586,-143,413,-194,642,-111,463,513,506,-109,644,14,500,-115,444,-177,721,243,865,-160,650,268,604,-72,815,341,221,411,576,336,524,319,349,346,628,320,151,13,537,221,865,63,-150,36,546,451,429,208,769,298,790,138,-91,-272,-47,-244,652,-281,726,221,657}
local ServerStorage = game:GetService("ServerStorage")
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local rng = Random.new(9)

-- Put the tycoon and earlier maps away (nothing hand-made is deleted)
local function stash(item)
	if not item then return end
	local folder = ServerStorage:FindFirstChild("MapBackup")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "MapBackup"
		folder.Parent = ServerStorage
	end
	item.Parent = folder
end
for _, name in {"CourseMap", "Hole1_Old", "Hole1", "Buttons"} do
	stash(workspace:FindFirstChild(name))
end
for _, s in game:GetService("ServerScriptService"):GetChildren() do
	if s:IsA("Script") and s.Source:find("STARTING_CASH", 1, true) then
		s.Enabled = false
	end
end
local previous = workspace:FindFirstChild("ValleyMap")
if previous then previous:Destroy() end

local base = workspace:FindFirstChild("Baseplate")
if not base then
	base = Instance.new("Part")
	base.Name = "Baseplate"
	base.Locked = true
	base.Parent = workspace
end
base.Anchored = true
base.Size = V(1260, 16, 1460)
base.Position = V(60, -8, 290)
base.Color = rgb(110, 100, 60)
base.Material = M.Grass
local grid = base:FindFirstChildOfClass("Texture")
if grid then grid:Destroy() end

local map = Instance.new("Model")
map.Name = "ValleyMap"
local parent = map

local function group(name)
	local g = Instance.new("Model")
	g.Name = name
	g.Parent = map
	parent = g
	return g
end

local function add(name, size, cf, color, material, solid, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = solid == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function rot(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function pole(name, frame, height, width, color, material)
	add(name, V(height, width, width), frame * CFrame.new(0, height / 2, 0) * rot(0, 0, 90), color, material, true, Enum.PartType.Cylinder)
end

local function disc(name, x, z, diameter, top, color, material, solid)
	add(name, V(0.4, diameter, diameter), CFrame.new(x, top - 0.2, z) * rot(0, 0, 90), color, material, solid, Enum.PartType.Cylinder)
end

-- Fill an outline with thin strips. rings = { {x,z,x,z,...}, ... }
local function fill(name, rings, step, top, color, material, vary)
	local low, high = math.huge, -math.huge
	for _, r in rings do
		for i = 2, #r, 2 do
			low = math.min(low, r[i])
			high = math.max(high, r[i])
		end
	end
	local z = low
	while z < high do
		local mid = z + step / 2
		local hits = {}
		for _, r in rings do
			local n = #r
			for i = 1, n, 2 do
				local x1, z1 = r[i], r[i + 1]
				local j = (i + 2 > n) and 1 or i + 2
				local x2, z2 = r[j], r[j + 1]
				if (z1 > mid) ~= (z2 > mid) then
					table.insert(hits, x1 + (mid - z1) * (x2 - x1) / (z2 - z1))
				end
			end
		end
		table.sort(hits)
		for i = 1, #hits - 1, 2 do
			local width = hits[i + 1] - hits[i]
			if width > 0.1 then
				local c = color
				if vary then
					local d = rng:NextInteger(-vary, vary) / 255
					c = Color3.new(math.clamp(c.R + d, 0, 1), math.clamp(c.G + d, 0, 1), math.clamp(c.B + d, 0, 1))
				end
				add(name, V(width, 0.2, step), CFrame.new((hits[i] + hits[i + 1]) / 2, top - 0.1, mid), c, material, true)
			end
		end
		z = z + step
	end
end

local function line(name, pts, width, top, color, material)
	for i = 1, #pts - 3, 2 do
		local a, b = V(pts[i], 0, pts[i + 1]), V(pts[i + 2], 0, pts[i + 3])
		local length = (b - a).Magnitude
		if length > 0.1 then
			local y = top - 0.1 - (i % 4) * 0.004
			local up = V(0, y, 0)
			add(name, V(width, 0.2, length + width * 0.4), CFrame.lookAt((a + b) / 2 + up, b + up), color, material, true)
		end
	end
end

local function text(part, face, value)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = value
	label.TextScaled = true
	label.TextColor3 = rgb(225, 215, 185)
	label.Parent = gui
end

-- Roads, parking and paths
group("Roads")
for i, r in ROADS do
	line("Road", r[2], r[1], 0.1 + i * 0.002, rgb(70, 70, 68), M.Asphalt)
end
for _, f in PARKING do
	fill("ParkingLot", f, 4, 0.16, rgb(74, 74, 70), M.Asphalt, 4)
end
for i, p in PATHS do
	line("CartPath", p, 5, 0.3 + i * 0.003, rgb(135, 125, 110), M.Concrete)
end

-- Course surfaces
group("Fairways")
for i, f in FAIRWAYS do
	fill("Fairway", f, 4, 0.18 + i * 0.003, rgb(132, 122, 66), M.Grass, 9)
end
group("Tees")
for _, f in TEES do
	fill("Tee", f, 2, 0.4, rgb(100, 105, 55), M.Grass, 4)
end
group("Greens")
for _, f in GREENS do
	fill("Green", f, 2, 0.4, rgb(115, 122, 60), M.Grass, 4)
end
group("Bunkers")
for _, f in BUNKERS do
	fill("Bunker", f, 2, 0.46, rgb(150, 128, 92), M.Sand, 6)
end

-- Water
group("Water")
for _, f in POND do
	fill("Pond", f, 4, 0.22, rgb(70, 72, 55), M.Mud, 3)
end
for _, s in STREAM do
	line("StreamBank", s, 12, 0.24, rgb(90, 75, 55), M.Mud)
	line("Stream", s, 6, 0.34, rgb(70, 90, 88), M.Glass)
end
for _, b in BRIDGES do
	line("Bridge", b, 7, 0.8, rgb(90, 68, 48), M.WoodPlanks)
end

-- Driving range and covered tee line
group("DrivingRange")
for _, f in RANGE do
	fill("Range", f, 4, 0.12, rgb(124, 115, 66), M.Grass, 6)
	local r = f[1]
	local cx, count = 0, 0
	for i = 1, #r, 2 do
		cx = cx + r[i]
		count = count + 1
	end
	cx = cx / count
	for i = 1, 4 do
		local sign = add("DistanceSign", V(10, 5, 0.4), CFrame.new(cx - 30 + i * 12, 5, 110 + i * 91) * rot(0, 0, rng:NextNumber(-14, 14)), rgb(120, 110, 90), M.WoodPlanks)
		text(sign, Enum.NormalId.Front, tostring(i * 50))
		add("SignPost", V(0.6, 4, 0.6), CFrame.new(cx - 30 + i * 12, 2, 110 + i * 91), rgb(80, 60, 42), M.Wood)
	end
	for i = 1, 70 do
		add("RangeBall", V(0.5, 0.5, 0.5), CFrame.new(cx + rng:NextNumber(-60, 60), 0.35, rng:NextNumber(170, 430)), rgb(205, 200, 180), M.SmoothPlastic, false, Enum.PartType.Ball)
	end
end
for _, f in SHELTER do
	fill("RangeRoof", f, 4, 10, rgb(95, 72, 55), M.CorrodedMetal, 8)
	fill("RangeMat", f, 4, 0.28, rgb(70, 85, 60), M.Fabric, 6)
	for i = 1, #f[1], 2 do
		pole("RangePost", CFrame.new(f[1][i], 0, f[1][i + 1]), 10, 0.8, rgb(85, 65, 50), M.Wood)
	end
end

-- Overgrown mini golf
group("MiniGolf")
for _, f in MINI do
	fill("MiniGround", f, 4, 0.15, rgb(95, 100, 65), M.Ground, 5)
	local r, cx, cz = f[1], 0, 0
	for i = 1, #r, 2 do
		cx = cx + r[i] / (#r / 2)
		cz = cz + r[i + 1] / (#r / 2)
	end
	for row = -1, 1 do
		for col = -1, 1 do
			local c = CFrame.new(cx + col * 18, 0.2, cz + row * 22) * rot(0, rng:NextNumber(-25, 25), 0)
			add("MiniFelt", V(6, 0.2, 14), c, rgb(70, 110, 80), M.Fabric, true)
			add("MiniRail", V(0.5, 1, 14), c * CFrame.new(-3.2, 0.3, 0), rgb(105, 75, 55), M.Wood, true)
			add("MiniRail", V(0.5, 1, 14), c * CFrame.new(3.2, 0.3, 0) * rot(0, rng:NextNumber(-4, 4), 0), rgb(105, 75, 55), M.Wood, true)
		end
	end
end

-- Cups, flags and hole signs: {number, par, yards, line, green x, green z}
for _, h in HOLES do
	group("Hole" .. h[1])
	local pts, gx, gz = h[4], h[5], h[6]
	disc("Cup", gx, gz, 4, 0.45, rgb(15, 15, 15), M.SmoothPlastic, false)
	local flag = CFrame.new(gx, 0, gz) * rot(rng:NextNumber(-8, 8), rng:NextNumber(0, 360), rng:NextNumber(6, 16))
	pole("FlagPole", flag, 12, 0.3, rgb(110, 85, 60), M.CorrodedMetal)
	add("Flag", V(2, 1.2, 0.1), flag * CFrame.new(1, 10.5, 0), rgb(120, 70, 65), M.Fabric)

	local start = V(pts[1], 0, pts[2])
	local dir = (V(pts[3], 0, pts[4]) - start).Unit
	local spot = start + dir:Cross(V(0, 1, 0)) * 10 + V(0, 4, 0)
	local sign = add("HoleSign", V(7, 3.5, 0.4), CFrame.lookAt(spot, spot - dir) * rot(0, 0, rng:NextNumber(-9, 9)), rgb(95, 78, 58), M.WoodPlanks)
	text(sign, Enum.NormalId.Front, "HOLE " .. h[1] .. "\nPAR " .. h[2] .. "  " .. h[3] .. " YDS")
	add("SignPost", V(0.5, 4, 0.5), CFrame.new(spot - V(0, 2, 0) + dir * 0.5), rgb(80, 60, 42), M.Wood, true)

	-- Weeds and dirt along the hole
	for i = 1, #pts - 3, 2 do
		local a, b = V(pts[i], 0, pts[i + 1]), V(pts[i + 2], 0, pts[i + 3])
		local side = (b - a).Unit:Cross(V(0, 1, 0))
		for _ = 1, math.floor((b - a).Magnitude / 5) do
			local height = rng:NextNumber(0.6, 2.4)
			local p = a:Lerp(b, rng:NextNumber(0.1, 0.85)) + side * rng:NextNumber(-28, 28)
			add("Weed", V(0.2, height, 0.2), CFrame.new(p.X, height / 2, p.Z) * rot(rng:NextNumber(-18, 18), 0, rng:NextNumber(-18, 18)), rgb(100, 102, 50), M.Grass)
		end
	end
end

-- Dead trees
group("DeadTrees")
local bark = rgb(75, 62, 50)
for i = 1, #TREES, 2 do
	local height = rng:NextNumber(14, 26)
	local frame = CFrame.new(TREES[i], 0, TREES[i + 1]) * rot(rng:NextNumber(-9, 9), rng:NextNumber(0, 360), rng:NextNumber(-9, 9))
	pole("Trunk", frame, height, 1.8, bark, M.Wood)
	for n = 1, 3 do
		add("Branch", V(0.5, 6, 0.5), frame * CFrame.new(0, height * (0.4 + n * 0.15), 0) * rot(0, n * 115, 0) * rot(0, 0, 50) * CFrame.new(0, 3, 0), bark, M.Wood)
	end
end

map.Parent = workspace
print("Map built: " .. #map:GetDescendants() .. " objects")
