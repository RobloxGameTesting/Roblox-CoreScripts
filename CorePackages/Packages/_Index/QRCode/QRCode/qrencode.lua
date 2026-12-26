local dict = {
	[0] = { 0, 0, 0, 0, 0, 0, 0, 0 }, { 1, 0, 0, 0, 0, 0, 0, 0 }, { 0, 1, 0, 0, 0, 0, 0, 0 },
	{ 1, 1, 0, 0, 0, 0, 0, 0 },
	{ 0, 0, 1, 0, 0, 0, 0, 0 }, { 1, 0, 1, 0, 0, 0, 0, 0 }, { 0, 1, 1, 0, 0, 0, 0, 0 }, { 1, 1, 1, 0, 0, 0, 0, 0 },
	{ 0, 0, 0, 1, 0, 0, 0, 0 }, { 1, 0, 0, 1, 0, 0, 0, 0 }, { 0, 1, 0, 1, 0, 0, 0, 0 }, { 1, 1, 0, 1, 0, 0, 0, 0 },
	{ 0, 0, 1, 1, 0, 0, 0, 0 }, { 1, 0, 1, 1, 0, 0, 0, 0 }, { 0, 1, 1, 1, 0, 0, 0, 0 }, { 1, 1, 1, 1, 0, 0, 0, 0 },
	{ 0, 0, 0, 0, 1, 0, 0, 0 }, { 1, 0, 0, 0, 1, 0, 0, 0 }, { 0, 1, 0, 0, 1, 0, 0, 0 }, { 1, 1, 0, 0, 1, 0, 0, 0 },
	{ 0, 0, 1, 0, 1, 0, 0, 0 }, { 1, 0, 1, 0, 1, 0, 0, 0 }, { 0, 1, 1, 0, 1, 0, 0, 0 }, { 1, 1, 1, 0, 1, 0, 0, 0 },
	{ 0, 0, 0, 1, 1, 0, 0, 0 }, { 1, 0, 0, 1, 1, 0, 0, 0 }, { 0, 1, 0, 1, 1, 0, 0, 0 }, { 1, 1, 0, 1, 1, 0, 0, 0 },
	{ 0, 0, 1, 1, 1, 0, 0, 0 }, { 1, 0, 1, 1, 1, 0, 0, 0 }, { 0, 1, 1, 1, 1, 0, 0, 0 }, { 1, 1, 1, 1, 1, 0, 0, 0 },
	{ 0, 0, 0, 0, 0, 1, 0, 0 }, { 1, 0, 0, 0, 0, 1, 0, 0 }, { 0, 1, 0, 0, 0, 1, 0, 0 }, { 1, 1, 0, 0, 0, 1, 0, 0 },
	{ 0, 0, 1, 0, 0, 1, 0, 0 }, { 1, 0, 1, 0, 0, 1, 0, 0 }, { 0, 1, 1, 0, 0, 1, 0, 0 }, { 1, 1, 1, 0, 0, 1, 0, 0 },
	{ 0, 0, 0, 1, 0, 1, 0, 0 }, { 1, 0, 0, 1, 0, 1, 0, 0 }, { 0, 1, 0, 1, 0, 1, 0, 0 }, { 1, 1, 0, 1, 0, 1, 0, 0 },
	{ 0, 0, 1, 1, 0, 1, 0, 0 }, { 1, 0, 1, 1, 0, 1, 0, 0 }, { 0, 1, 1, 1, 0, 1, 0, 0 }, { 1, 1, 1, 1, 0, 1, 0, 0 },
	{ 0, 0, 0, 0, 1, 1, 0, 0 }, { 1, 0, 0, 0, 1, 1, 0, 0 }, { 0, 1, 0, 0, 1, 1, 0, 0 }, { 1, 1, 0, 0, 1, 1, 0, 0 },
	{ 0, 0, 1, 0, 1, 1, 0, 0 }, { 1, 0, 1, 0, 1, 1, 0, 0 }, { 0, 1, 1, 0, 1, 1, 0, 0 }, { 1, 1, 1, 0, 1, 1, 0, 0 },
	{ 0, 0, 0, 1, 1, 1, 0, 0 }, { 1, 0, 0, 1, 1, 1, 0, 0 }, { 0, 1, 0, 1, 1, 1, 0, 0 }, { 1, 1, 0, 1, 1, 1, 0, 0 },
	{ 0, 0, 1, 1, 1, 1, 0, 0 }, { 1, 0, 1, 1, 1, 1, 0, 0 }, { 0, 1, 1, 1, 1, 1, 0, 0 }, { 1, 1, 1, 1, 1, 1, 0, 0 },
	{ 0, 0, 0, 0, 0, 0, 1, 0 }, { 1, 0, 0, 0, 0, 0, 1, 0 }, { 0, 1, 0, 0, 0, 0, 1, 0 }, { 1, 1, 0, 0, 0, 0, 1, 0 },
	{ 0, 0, 1, 0, 0, 0, 1, 0 }, { 1, 0, 1, 0, 0, 0, 1, 0 }, { 0, 1, 1, 0, 0, 0, 1, 0 }, { 1, 1, 1, 0, 0, 0, 1, 0 },
	{ 0, 0, 0, 1, 0, 0, 1, 0 }, { 1, 0, 0, 1, 0, 0, 1, 0 }, { 0, 1, 0, 1, 0, 0, 1, 0 }, { 1, 1, 0, 1, 0, 0, 1, 0 },
	{ 0, 0, 1, 1, 0, 0, 1, 0 }, { 1, 0, 1, 1, 0, 0, 1, 0 }, { 0, 1, 1, 1, 0, 0, 1, 0 }, { 1, 1, 1, 1, 0, 0, 1, 0 },
	{ 0, 0, 0, 0, 1, 0, 1, 0 }, { 1, 0, 0, 0, 1, 0, 1, 0 }, { 0, 1, 0, 0, 1, 0, 1, 0 }, { 1, 1, 0, 0, 1, 0, 1, 0 },
	{ 0, 0, 1, 0, 1, 0, 1, 0 }, { 1, 0, 1, 0, 1, 0, 1, 0 }, { 0, 1, 1, 0, 1, 0, 1, 0 }, { 1, 1, 1, 0, 1, 0, 1, 0 },
	{ 0, 0, 0, 1, 1, 0, 1, 0 }, { 1, 0, 0, 1, 1, 0, 1, 0 }, { 0, 1, 0, 1, 1, 0, 1, 0 }, { 1, 1, 0, 1, 1, 0, 1, 0 },
	{ 0, 0, 1, 1, 1, 0, 1, 0 }, { 1, 0, 1, 1, 1, 0, 1, 0 }, { 0, 1, 1, 1, 1, 0, 1, 0 }, { 1, 1, 1, 1, 1, 0, 1, 0 },
	{ 0, 0, 0, 0, 0, 1, 1, 0 }, { 1, 0, 0, 0, 0, 1, 1, 0 }, { 0, 1, 0, 0, 0, 1, 1, 0 }, { 1, 1, 0, 0, 0, 1, 1, 0 },
	{ 0, 0, 1, 0, 0, 1, 1, 0 }, { 1, 0, 1, 0, 0, 1, 1, 0 }, { 0, 1, 1, 0, 0, 1, 1, 0 }, { 1, 1, 1, 0, 0, 1, 1, 0 },
	{ 0, 0, 0, 1, 0, 1, 1, 0 }, { 1, 0, 0, 1, 0, 1, 1, 0 }, { 0, 1, 0, 1, 0, 1, 1, 0 }, { 1, 1, 0, 1, 0, 1, 1, 0 },
	{ 0, 0, 1, 1, 0, 1, 1, 0 }, { 1, 0, 1, 1, 0, 1, 1, 0 }, { 0, 1, 1, 1, 0, 1, 1, 0 }, { 1, 1, 1, 1, 0, 1, 1, 0 },
	{ 0, 0, 0, 0, 1, 1, 1, 0 }, { 1, 0, 0, 0, 1, 1, 1, 0 }, { 0, 1, 0, 0, 1, 1, 1, 0 }, { 1, 1, 0, 0, 1, 1, 1, 0 },
	{ 0, 0, 1, 0, 1, 1, 1, 0 }, { 1, 0, 1, 0, 1, 1, 1, 0 }, { 0, 1, 1, 0, 1, 1, 1, 0 }, { 1, 1, 1, 0, 1, 1, 1, 0 },
	{ 0, 0, 0, 1, 1, 1, 1, 0 }, { 1, 0, 0, 1, 1, 1, 1, 0 }, { 0, 1, 0, 1, 1, 1, 1, 0 }, { 1, 1, 0, 1, 1, 1, 1, 0 },
	{ 0, 0, 1, 1, 1, 1, 1, 0 }, { 1, 0, 1, 1, 1, 1, 1, 0 }, { 0, 1, 1, 1, 1, 1, 1, 0 }, { 1, 1, 1, 1, 1, 1, 1, 0 },
	{ 0, 0, 0, 0, 0, 0, 0, 1 }, { 1, 0, 0, 0, 0, 0, 0, 1 }, { 0, 1, 0, 0, 0, 0, 0, 1 }, { 1, 1, 0, 0, 0, 0, 0, 1 },
	{ 0, 0, 1, 0, 0, 0, 0, 1 }, { 1, 0, 1, 0, 0, 0, 0, 1 }, { 0, 1, 1, 0, 0, 0, 0, 1 }, { 1, 1, 1, 0, 0, 0, 0, 1 },
	{ 0, 0, 0, 1, 0, 0, 0, 1 }, { 1, 0, 0, 1, 0, 0, 0, 1 }, { 0, 1, 0, 1, 0, 0, 0, 1 }, { 1, 1, 0, 1, 0, 0, 0, 1 },
	{ 0, 0, 1, 1, 0, 0, 0, 1 }, { 1, 0, 1, 1, 0, 0, 0, 1 }, { 0, 1, 1, 1, 0, 0, 0, 1 }, { 1, 1, 1, 1, 0, 0, 0, 1 },
	{ 0, 0, 0, 0, 1, 0, 0, 1 }, { 1, 0, 0, 0, 1, 0, 0, 1 }, { 0, 1, 0, 0, 1, 0, 0, 1 }, { 1, 1, 0, 0, 1, 0, 0, 1 },
	{ 0, 0, 1, 0, 1, 0, 0, 1 }, { 1, 0, 1, 0, 1, 0, 0, 1 }, { 0, 1, 1, 0, 1, 0, 0, 1 }, { 1, 1, 1, 0, 1, 0, 0, 1 },
	{ 0, 0, 0, 1, 1, 0, 0, 1 }, { 1, 0, 0, 1, 1, 0, 0, 1 }, { 0, 1, 0, 1, 1, 0, 0, 1 }, { 1, 1, 0, 1, 1, 0, 0, 1 },
	{ 0, 0, 1, 1, 1, 0, 0, 1 }, { 1, 0, 1, 1, 1, 0, 0, 1 }, { 0, 1, 1, 1, 1, 0, 0, 1 }, { 1, 1, 1, 1, 1, 0, 0, 1 },
	{ 0, 0, 0, 0, 0, 1, 0, 1 }, { 1, 0, 0, 0, 0, 1, 0, 1 }, { 0, 1, 0, 0, 0, 1, 0, 1 }, { 1, 1, 0, 0, 0, 1, 0, 1 },
	{ 0, 0, 1, 0, 0, 1, 0, 1 }, { 1, 0, 1, 0, 0, 1, 0, 1 }, { 0, 1, 1, 0, 0, 1, 0, 1 }, { 1, 1, 1, 0, 0, 1, 0, 1 },
	{ 0, 0, 0, 1, 0, 1, 0, 1 }, { 1, 0, 0, 1, 0, 1, 0, 1 }, { 0, 1, 0, 1, 0, 1, 0, 1 }, { 1, 1, 0, 1, 0, 1, 0, 1 },
	{ 0, 0, 1, 1, 0, 1, 0, 1 }, { 1, 0, 1, 1, 0, 1, 0, 1 }, { 0, 1, 1, 1, 0, 1, 0, 1 }, { 1, 1, 1, 1, 0, 1, 0, 1 },
	{ 0, 0, 0, 0, 1, 1, 0, 1 }, { 1, 0, 0, 0, 1, 1, 0, 1 }, { 0, 1, 0, 0, 1, 1, 0, 1 }, { 1, 1, 0, 0, 1, 1, 0, 1 },
	{ 0, 0, 1, 0, 1, 1, 0, 1 }, { 1, 0, 1, 0, 1, 1, 0, 1 }, { 0, 1, 1, 0, 1, 1, 0, 1 }, { 1, 1, 1, 0, 1, 1, 0, 1 },
	{ 0, 0, 0, 1, 1, 1, 0, 1 }, { 1, 0, 0, 1, 1, 1, 0, 1 }, { 0, 1, 0, 1, 1, 1, 0, 1 }, { 1, 1, 0, 1, 1, 1, 0, 1 },
	{ 0, 0, 1, 1, 1, 1, 0, 1 }, { 1, 0, 1, 1, 1, 1, 0, 1 }, { 0, 1, 1, 1, 1, 1, 0, 1 }, { 1, 1, 1, 1, 1, 1, 0, 1 },
	{ 0, 0, 0, 0, 0, 0, 1, 1 }, { 1, 0, 0, 0, 0, 0, 1, 1 }, { 0, 1, 0, 0, 0, 0, 1, 1 }, { 1, 1, 0, 0, 0, 0, 1, 1 },
	{ 0, 0, 1, 0, 0, 0, 1, 1 }, { 1, 0, 1, 0, 0, 0, 1, 1 }, { 0, 1, 1, 0, 0, 0, 1, 1 }, { 1, 1, 1, 0, 0, 0, 1, 1 },
	{ 0, 0, 0, 1, 0, 0, 1, 1 }, { 1, 0, 0, 1, 0, 0, 1, 1 }, { 0, 1, 0, 1, 0, 0, 1, 1 }, { 1, 1, 0, 1, 0, 0, 1, 1 },
	{ 0, 0, 1, 1, 0, 0, 1, 1 }, { 1, 0, 1, 1, 0, 0, 1, 1 }, { 0, 1, 1, 1, 0, 0, 1, 1 }, { 1, 1, 1, 1, 0, 0, 1, 1 },
	{ 0, 0, 0, 0, 1, 0, 1, 1 }, { 1, 0, 0, 0, 1, 0, 1, 1 }, { 0, 1, 0, 0, 1, 0, 1, 1 }, { 1, 1, 0, 0, 1, 0, 1, 1 },
	{ 0, 0, 1, 0, 1, 0, 1, 1 }, { 1, 0, 1, 0, 1, 0, 1, 1 }, { 0, 1, 1, 0, 1, 0, 1, 1 }, { 1, 1, 1, 0, 1, 0, 1, 1 },
	{ 0, 0, 0, 1, 1, 0, 1, 1 }, { 1, 0, 0, 1, 1, 0, 1, 1 }, { 0, 1, 0, 1, 1, 0, 1, 1 }, { 1, 1, 0, 1, 1, 0, 1, 1 },
	{ 0, 0, 1, 1, 1, 0, 1, 1 }, { 1, 0, 1, 1, 1, 0, 1, 1 }, { 0, 1, 1, 1, 1, 0, 1, 1 }, { 1, 1, 1, 1, 1, 0, 1, 1 },
	{ 0, 0, 0, 0, 0, 1, 1, 1 }, { 1, 0, 0, 0, 0, 1, 1, 1 }, { 0, 1, 0, 0, 0, 1, 1, 1 }, { 1, 1, 0, 0, 0, 1, 1, 1 },
	{ 0, 0, 1, 0, 0, 1, 1, 1 }, { 1, 0, 1, 0, 0, 1, 1, 1 }, { 0, 1, 1, 0, 0, 1, 1, 1 }, { 1, 1, 1, 0, 0, 1, 1, 1 },
	{ 0, 0, 0, 1, 0, 1, 1, 1 }, { 1, 0, 0, 1, 0, 1, 1, 1 }, { 0, 1, 0, 1, 0, 1, 1, 1 }, { 1, 1, 0, 1, 0, 1, 1, 1 },
	{ 0, 0, 1, 1, 0, 1, 1, 1 }, { 1, 0, 1, 1, 0, 1, 1, 1 }, { 0, 1, 1, 1, 0, 1, 1, 1 }, { 1, 1, 1, 1, 0, 1, 1, 1 },
	{ 0, 0, 0, 0, 1, 1, 1, 1 }, { 1, 0, 0, 0, 1, 1, 1, 1 }, { 0, 1, 0, 0, 1, 1, 1, 1 }, { 1, 1, 0, 0, 1, 1, 1, 1 },
	{ 0, 0, 1, 0, 1, 1, 1, 1 }, { 1, 0, 1, 0, 1, 1, 1, 1 }, { 0, 1, 1, 0, 1, 1, 1, 1 }, { 1, 1, 1, 0, 1, 1, 1, 1 },
	{ 0, 0, 0, 1, 1, 1, 1, 1 }, { 1, 0, 0, 1, 1, 1, 1, 1 }, { 0, 1, 0, 1, 1, 1, 1, 1 }, { 1, 1, 0, 1, 1, 1, 1, 1 },
	{ 0, 0, 1, 1, 1, 1, 1, 1 }, { 1, 0, 1, 1, 1, 1, 1, 1 }, { 0, 1, 1, 1, 1, 1, 1, 1 }, { 1, 1, 1, 1, 1, 1, 1, 1 },
}

local function tbl_to_number(list) -- 1 equivalent call inferred from this helper
	local sum = 0
	local v = 1
	for i = 1, #list do
		sum += list[i] * v
		v *= 2
	end
	return sum
end

local function bit_xor(a, b)
	local entry = dict[a]
	local entry2 = dict[b]
	local list = {}
	for i = 1, 8 do
		if entry[i] ~= entry2[i] then
			list[i] = 1
		else
			list[i] = 0
		end
	end

	return tbl_to_number(list) -- inferred equivalent call
end

local function binary(a, b)
	local text = string.format("%o", a)
	local dict = {
		["0"] = "000", ["1"] = "001", ["2"] = "010", ["3"] = "011",
		["4"] = "100", ["5"] = "101", ["6"] = "110", ["7"] = "111",
	}
	text = string.gsub(text, "(.)", function(key) return dict[key] end)

	text = string.gsub(text, "^0*(.*)$", "%1")
	local formatString = string.format("%%%ds", b)
	local text2 = string.format(formatString, text)
	return string.gsub(text2, " ", "0")
end

local function fill_matrix_position(list, char, key, key2) -- 8 equivalent calls inferred from this helper
	if char == "1" then
		list[key][key2] = 2
	else
		list[key][key2] = -2
	end
end

local function get_mode(text): number -- 1 equivalent call inferred from this helper
	if string.match(text, "^[0-9]+$") then
		return 1
	elseif string.match(text, "^[0-9A-Z $%%*./:+-]+$") then
		return 2
	end
	return 4
end

local list = {
	{ 19, 16, 13, 9 }, { 34, 28, 22, 16 }, { 55, 44, 34, 26 }, { 80, 64, 48, 36 },
	{ 108, 86, 62, 46 }, { 136, 108, 76, 60 }, { 156, 124, 88, 66 }, { 194, 154, 110, 86 },
	{ 232, 182, 132, 100 }, { 274, 216, 154, 122 }, { 324, 254, 180, 140 }, { 370, 290, 206, 158 },
	{ 428, 334, 244, 180 }, { 461, 365, 261, 197 }, { 523, 415, 295, 223 }, { 589, 453, 325, 253 },
	{ 647, 507, 367, 283 }, { 721, 563, 397, 313 }, { 795, 627, 445, 341 }, { 861, 669, 485, 385 },
	{ 932, 714, 512, 406 }, { 1006, 782, 568, 442 }, { 1094, 860, 614, 464 }, { 1174, 914, 664, 514 },
	{ 1276, 1000, 718, 538 }, { 1370, 1062, 754, 596 }, { 1468, 1128, 808, 628 }, { 1531, 1193, 871, 661 },
	{ 1631, 1267, 911, 701 }, { 1735, 1373, 985, 745 }, { 1843, 1455, 1033, 793 }, { 1955, 1541, 1115, 845 },
	{ 2071, 1631, 1171, 901 }, { 2191, 1725, 1231, 961 }, { 2306, 1812, 1286, 986 }, { 2434, 1914, 1354, 1054 },
	{ 2566, 1992, 1426, 1096 }, { 2702, 2102, 1502, 1142 }, { 2812, 2216, 1582, 1222 }, { 2956, 2334, 1666, 1276 },
}

local function get_version_eclevel(len, version, value: number?)
	local currentVersion = version
	if version == 4 then
		currentVersion = 3
	elseif version == 8 then
		currentVersion = 4
	end
	assert(currentVersion <= 4)

	local entry
	local list2 = { { 10, 9, 8, 8 }, { 12, 11, 16, 10 }, { 14, 13, 16, 12 } }
	local minIndex = 40
	local v = value or 1
	local start, limit = 1, 4
	if value and value >= 1 and value <= 4 then
		start = value
		limit = value
	end
	for i = start, limit do
		for j = 1, #list do
			local v2 = list[j][i] * 8
			v2 -= 4
			if j < 10 then
				entry = list2[1][currentVersion]
			elseif j < 27 then
				entry = list2[2][currentVersion]
			elseif j <= 40 then
				entry = list2[3][currentVersion]
			end
			local difference = v2 - entry
			local v3
			if currentVersion == 1 then
				v3 = math.floor(difference * 3 / 10)
			elseif currentVersion == 2 then
				v3 = math.floor(difference * 2 / 11)
			elseif currentVersion == 3 then
				v3 = math.floor(difference * 1 / 8)
			else
				v3 = math.floor(difference * 1 / 13)
			end

			if v3 >= len then
				if not (j <= minIndex) then
					break
				end
				minIndex = j
				v = i
				break
			end
		end
	end

	return minIndex, v
end

local function get_length(list, versionEclevel, p)
	local v = p
	if p == 4 then
		v = 3
	elseif p == 8 then
		v = 4
	end
	assert(v <= 4)
	local list2 = { { 10, 9, 8, 8 }, { 12, 11, 16, 10 }, { 14, 13, 16, 12 } }
	local entry
	if versionEclevel < 10 then
		entry = list2[1][v]
	elseif versionEclevel < 27 then
		entry = list2[2][v]
	elseif versionEclevel <= 40 then
		entry = list2[3][v]
	else
		assert(false, "get_length, version > 40 not supported")
	end
	local length = binary(#list, entry)
	return length
end

local function get_version_eclevel_mode_bistringlength(list, value, p) -- 1 equivalent call inferred from this helper
	local v

	if p then
		assert(false, "not implemented")

		v = p
	else
		v = get_mode(list) -- inferred equivalent call
	end

	local versionEclevel, v2 = get_version_eclevel(#list, v, value)
	local length = get_length(list, versionEclevel, v)
	return versionEclevel, v2, binary(v, 4), v, length
end

local list2 = {
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
	36, -1, -1, -1, 37, 38, -1, -1, -1, -1, 39, 40, -1, 41, 42, 43,
	0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 44, -1, -1, -1, -1, -1,
	-1, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
	25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, -1, -1, -1, -1, -1,
}

local function encode_string_numeric(text) -- 1 equivalent call inferred from this helper
	local stringNumeric = ""
	local number
	string.gsub(text, "..?.?", function(list)
		number = tonumber(list)
		if #list == 3 then
			stringNumeric ..= binary(number, 10)
		elseif #list == 2 then
			stringNumeric ..= binary(number, 7)
		else
			stringNumeric ..= binary(number, 4)
		end
	end)
	return stringNumeric
end

local function encode_string_ascii(text) -- 1 equivalent call inferred from this helper
	local stringAscii = ""
	local v
	local item, item2
	string.gsub(text, "..?", function(text)
		if #text == 2 then
			item = list2[string.byte(string.sub(text, 1, 1))]
			item2 = list2[string.byte(string.sub(text, 2, 2))]
			v = item * 45 + item2
			stringAscii ..= binary(v, 11)
		else
			v = list2[string.byte(text)]
			stringAscii ..= binary(v, 6)
		end
	end)
	return stringAscii
end

local function encode_string_binary(text): string
	local list = {}
	string.gsub(text, ".", function(text)
		list[#list + 1] = binary(string.byte(text), 8)
	end)
	return table.concat(list)
end

local function encode_data(text, p) -- 1 equivalent call inferred from this helper
	if p == 1 then
		return encode_string_numeric(text) -- inferred equivalent call
	elseif p == 2 then
		return encode_string_ascii(text) -- inferred equivalent call
	elseif p == 4 then
		return encode_string_binary(text)
	end
	assert(false, "not implemented yet")
end

local function add_pad_data(versionEclevel, key, list3)
	local v = list[versionEclevel][key] * 8
	local count = math.min(4, v - #list3)
	if count > 0 then
		list3 ..= string.rep("0", count)
	end
	if math.fmod(#list3, 8) ~= 0 then
		local count2 = 8 - math.fmod(#list3, 8)
		list3 ..= string.rep("0", count2)
	end
	assert(math.fmod(#list3, 8) == 0)

	while v > #list3 do
		list3 ..= "11101100"
		if v > #list3 then
			list3 ..= "00010001"
		end
	end
	return list3
end

local dict2 = {
	[0] = 1, 2,
	4, 8, 16, 32, 64, 128, 29, 58, 116, 232, 205, 135, 19, 38, 76,
	152, 45, 90, 180, 117, 234, 201, 143, 3, 6, 12, 24, 48, 96, 192, 157,
	39, 78, 156, 37, 74, 148, 53, 106, 212, 181, 119, 238, 193, 159, 35, 70,
	140, 5, 10, 20, 40, 80, 160, 93, 186, 105, 210, 185, 111, 222, 161, 95,
	190, 97, 194, 153, 47, 94, 188, 101, 202, 137, 15, 30, 60, 120, 240, 253,
	231, 211, 187, 107, 214, 177, 127, 254, 225, 223, 163, 91, 182, 113, 226, 217,
	175, 67, 134, 17, 34, 68, 136, 13, 26, 52, 104, 208, 189, 103, 206, 129,
	31, 62, 124, 248, 237, 199, 147, 59, 118, 236, 197, 151, 51, 102, 204, 133,
	23, 46, 92, 184, 109, 218, 169, 79, 158, 33, 66, 132, 21, 42, 84, 168,
	77, 154, 41, 82, 164, 85, 170, 73, 146, 57, 114, 228, 213, 183, 115, 230,
	209, 191, 99, 198, 145, 63, 126, 252, 229, 215, 179, 123, 246, 241, 255, 227,
	219, 171, 75, 150, 49, 98, 196, 149, 55, 110, 220, 165, 87, 174, 65, 130,
	25, 50, 100, 200, 141, 7, 14, 28, 56, 112, 224, 221, 167, 83, 166, 81,
	162, 89, 178, 121, 242, 249, 239, 195, 155, 43, 86, 172, 69, 138, 9, 18,
	36, 72, 144, 61, 122, 244, 245, 247, 243, 251, 235, 203, 139, 11, 22, 44,
	88, 176, 125, 250, 233, 207, 131, 27, 54, 108, 216, 173, 71, 142, 0, 0,
}

local dict3 = {
	[0] = 256, 0,
	1, 25, 2, 50, 26, 198, 3, 223, 51, 238, 27, 104, 199, 75, 4,
	100, 224, 14, 52, 141, 239, 129, 28, 193, 105, 248, 200, 8, 76, 113, 5,
	138, 101, 47, 225, 36, 15, 33, 53, 147, 142, 218, 240, 18, 130, 69, 29,
	181, 194, 125, 106, 39, 249, 185, 201, 154, 9, 120, 77, 228, 114, 166, 6,
	191, 139, 98, 102, 221, 48, 253, 226, 152, 37, 179, 16, 145, 34, 136, 54,
	208, 148, 206, 143, 150, 219, 189, 241, 210, 19, 92, 131, 56, 70, 64, 30,
	66, 182, 163, 195, 72, 126, 110, 107, 58, 40, 84, 250, 133, 186, 61, 202,
	94, 155, 159, 10, 21, 121, 43, 78, 212, 229, 172, 115, 243, 167, 87, 7,
	112, 192, 247, 140, 128, 99, 13, 103, 74, 222, 237, 49, 197, 254, 24, 227,
	165, 153, 119, 38, 184, 180, 124, 17, 68, 146, 217, 35, 32, 137, 46, 55,
	63, 209, 91, 149, 188, 207, 205, 144, 135, 151, 178, 220, 252, 190, 97, 242,
	86, 211, 171, 20, 42, 93, 158, 132, 60, 57, 83, 71, 109, 65, 162, 31,
	45, 67, 216, 183, 123, 164, 118, 196, 23, 73, 236, 127, 12, 111, 246, 108,
	161, 59, 82, 41, 157, 85, 170, 251, 96, 134, 177, 187, 204, 62, 90, 203,
	89, 95, 176, 156, 169, 160, 81, 11, 245, 22, 235, 122, 117, 44, 215, 79,
	174, 213, 233, 230, 231, 173, 232, 116, 214, 244, 234, 168, 80, 88, 175,
}

local dict4 = {
	[7] = { 21, 102, 238, 149, 146, 229, 87, 0 },
	[10] = { 45, 32, 94, 64, 70, 118, 61, 46, 67, 251, 0 },
	[13] = { 78, 140, 206, 218, 130, 104, 106, 100, 86, 100, 176, 152, 74, 0 },
	[15] = { 105, 99, 5, 124, 140, 237, 58, 58, 51, 37, 202, 91, 61, 183, 8, 0 },
	[16] = { 120, 225, 194, 182, 169, 147, 191, 91, 3, 76, 161, 102, 109, 107, 104, 120, 0 },
	[17] = { 136, 163, 243, 39, 150, 99, 24, 147, 214, 206, 123, 239, 43, 78, 206, 139, 43, 0 },
	[18] = { 153, 96, 98, 5, 179, 252, 148, 152, 187, 79, 170, 118, 97, 184, 94, 158, 234, 215, 0 },
	[20] = { 190, 188, 212, 212, 164, 156, 239, 83, 225, 221, 180, 202, 187, 26, 163, 61, 50, 79, 60, 17, 0 },
	[22] = { 231, 165, 105, 160, 134, 219, 80, 98, 172, 8, 74, 200, 53, 221, 109, 14, 230, 93, 242, 247, 171, 210, 0 },
	[24] = {
		21, 227, 96, 87, 232, 117, 0, 111, 218, 228, 226, 192, 152, 169, 180, 159,
		126, 251, 117, 211, 48, 135, 121, 229, 0,
	},
	[26] = {
		70, 218, 145, 153, 227, 48, 102, 13, 142,
		245, 21, 161, 53, 165, 28, 111, 201, 145,
		17, 118, 182, 103, 2, 158, 125, 173, 0,
	},
	[28] = {
		123, 9, 37, 242, 119, 212, 195, 42, 87, 245, 43, 21, 201, 232, 27, 205,
		147, 195, 190, 110, 180, 108, 234, 224, 104, 200, 223, 168, 0,
	},
	[30] = {
		180, 192, 40, 238, 216, 251, 37, 156, 130, 224, 193, 226, 173, 42, 125, 222,
		96, 239, 86, 110, 48, 50, 182, 179, 31, 216, 152, 145, 173, 41, 0,
	},
}

local function convert_bitstring_to_bytes(text) -- 1 equivalent call inferred from this helper
	local bitstringToBytes = {}
	string.gsub(text, "(........)", function(p)
		bitstringToBytes[#bitstringToBytes + 1] = tonumber(p, 2)
	end)
	return bitstringToBytes
end

local function get_generator_polynominal_adjusted(key: number, start)
	local generatorPolynominalAdjusted = { [0] = 0 }
	for i = 0, start - key - 1 do
		generatorPolynominalAdjusted[i] = 0
	end
	local entry = dict4[key]
	for i = 1, key + 1 do
		generatorPolynominalAdjusted[start - key + i - 1] = entry[i]
	end
	return generatorPolynominalAdjusted
end

local function convert_to_alpha(list) -- 2 equivalent calls inferred from this helper
	local result = {}
	for i = 0, #list do
		result[i] = dict3[list[i]]
	end
	return result
end

local function convert_to_int(list, _) -- 2 equivalent calls inferred from this helper
	local result = {}
	for i = 0, #list do
		result[i] = dict2[list[i]]
	end
	return result
end

local function calculate_error_correction(text, p: number)
	local v
	if type(text) == "string" then
		v = convert_bitstring_to_bytes(text) -- inferred equivalent call
	elseif type(text) == "table" then
		v = text
	else
		assert(false, "Unknown type for data: %s", type(text))
	end
	local len = #v

	local start = len + p - 1

	local entries = {}

	for i = 1, len do
		entries[start - i + 1] = v[i]
	end
	for i = 1, start - len do
		entries[i] = 0
	end
	entries[0] = 0
	local result = convert_to_alpha(entries) -- inferred equivalent call
	while start >= p do
		local generatorPolynominalAdjusted = get_generator_polynominal_adjusted(p, start)

		local entry = result[start]
		for i = start, start - p, -1 do
			if entry ~= 256 then
				if generatorPolynominalAdjusted[i] + entry >= 255 then
					generatorPolynominalAdjusted[i] = math.fmod(generatorPolynominalAdjusted[i] + entry, 255)
				else
					generatorPolynominalAdjusted[i] += entry
				end
			else
				generatorPolynominalAdjusted[i] = 256
			end
		end
		for i = start - p - 1, 0, -1 do
			generatorPolynominalAdjusted[i] = 256
		end

		local result2 = convert_to_int(generatorPolynominalAdjusted) -- inferred equivalent call
		local result3 = convert_to_int(result) -- inferred equivalent call

		local list = {}
		for i = start, 0, -1 do
			list[i] = bit_xor(result2[i], result3[i])
		end

		for i = start, 0, -1 do
			if i < p or list[i] ~= 0 then
				break
			end

			list[i] = nil
			start -= 1
		end

		entries = list
		result = convert_to_alpha(entries) -- inferred equivalent call
	end
	local entries2 = {}

	for i = #entries, 0, -1 do
		entries2[#entries2 + 1] = entries[i]
	end
	return entries2
end

local list3 = {
	{ { 1, { 26, 19, 2 } }, { 1, { 26, 16, 4 } }, { 1, { 26, 13, 6 } }, { 1, { 26, 9, 8 } } },
	{ { 1, { 44, 34, 4 } }, { 1, { 44, 28, 8 } }, { 1, { 44, 22, 11 } }, { 1, { 44, 16, 14 } } },
	{ { 1, { 70, 55, 7 } }, { 1, { 70, 44, 13 } }, { 2, { 35, 17, 9 } }, { 2, { 35, 13, 11 } } },
	{ { 1, { 100, 80, 10 } }, { 2, { 50, 32, 9 } }, { 2, { 50, 24, 13 } }, { 4, { 25, 9, 8 } } },
	{
		{ 1, { 134, 108, 13 } },
		{ 2, { 67, 43, 12 } },
		{ 2, { 33, 15, 9 }, 2, { 34, 16, 9 } },
		{ 2, { 33, 11, 11 }, 2, { 34, 12, 11 } },
	},
	{ { 2, { 86, 68, 9 } }, { 4, { 43, 27, 8 } }, { 4, { 43, 19, 12 } }, { 4, { 43, 15, 14 } } },
	{
		{ 2, { 98, 78, 10 } },
		{ 4, { 49, 31, 9 } },
		{ 2, { 32, 14, 9 }, 4, { 33, 15, 9 } },
		{ 4, { 39, 13, 13 }, 1, { 40, 14, 13 } },
	},
	{
		{ 2, { 121, 97, 12 } },
		{ 2, { 60, 38, 11 }, 2, { 61, 39, 11 } },
		{ 4, { 40, 18, 11 }, 2, { 41, 19, 11 } },
		{ 4, { 40, 14, 13 }, 2, { 41, 15, 13 } },
	},
	{
		{ 2, { 146, 116, 15 } },
		{ 3, { 58, 36, 11 }, 2, { 59, 37, 11 } },
		{ 4, { 36, 16, 10 }, 4, { 37, 17, 10 } },
		{ 4, { 36, 12, 12 }, 4, { 37, 13, 12 } },
	},
	{
		{ 2, { 86, 68, 9 }, 2, { 87, 69, 9 } },
		{ 4, { 69, 43, 13 }, 1, { 70, 44, 13 } },
		{ 6, { 43, 19, 12 }, 2, { 44, 20, 12 } },
		{ 6, { 43, 15, 14 }, 2, { 44, 16, 14 } },
	},
	{
		{ 4, { 101, 81, 10 } },
		{ 1, { 80, 50, 15 }, 4, { 81, 51, 15 } },
		{ 4, { 50, 22, 14 }, 4, { 51, 23, 14 } },
		{ 3, { 36, 12, 12 }, 8, { 37, 13, 12 } },
	},
	{
		{ 2, { 116, 92, 12 }, 2, { 117, 93, 12 } },
		{ 6, { 58, 36, 11 }, 2, { 59, 37, 11 } },
		{ 4, { 46, 20, 13 }, 6, { 47, 21, 13 } },
		{ 7, { 42, 14, 14 }, 4, { 43, 15, 14 } },
	},
	{
		{ 4, { 133, 107, 13 } },
		{ 8, { 59, 37, 11 }, 1, { 60, 38, 11 } },
		{ 8, { 44, 20, 12 }, 4, { 45, 21, 12 } },
		{ 12, { 33, 11, 11 }, 4, { 34, 12, 11 } },
	},
	{
		{ 3, { 145, 115, 15 }, 1, { 146, 116, 15 } },
		{ 4, { 64, 40, 12 }, 5, { 65, 41, 12 } },
		{ 11, { 36, 16, 10 }, 5, { 37, 17, 10 } },
		{ 11, { 36, 12, 12 }, 5, { 37, 13, 12 } },
	},
	{
		{ 5, { 109, 87, 11 }, 1, { 110, 88, 11 } },
		{ 5, { 65, 41, 12 }, 5, { 66, 42, 12 } },
		{ 5, { 54, 24, 15 }, 7, { 55, 25, 15 } },
		{ 11, { 36, 12, 12 }, 7, { 37, 13, 12 } },
	},
	{
		{ 5, { 122, 98, 12 }, 1, { 123, 99, 12 } },
		{ 7, { 73, 45, 14 }, 3, { 74, 46, 14 } },
		{ 15, { 43, 19, 12 }, 2, { 44, 20, 12 } },
		{ 3, { 45, 15, 15 }, 13, { 46, 16, 15 } },
	},
	{
		{ 1, { 135, 107, 14 }, 5, { 136, 108, 14 } },
		{ 10, { 74, 46, 14 }, 1, { 75, 47, 14 } },
		{ 1, { 50, 22, 14 }, 15, { 51, 23, 14 } },
		{ 2, { 42, 14, 14 }, 17, { 43, 15, 14 } },
	},
	{
		{ 5, { 150, 120, 15 }, 1, { 151, 121, 15 } },
		{ 9, { 69, 43, 13 }, 4, { 70, 44, 13 } },
		{ 17, { 50, 22, 14 }, 1, { 51, 23, 14 } },
		{ 2, { 42, 14, 14 }, 19, { 43, 15, 14 } },
	},
	{
		{ 3, { 141, 113, 14 }, 4, { 142, 114, 14 } },
		{ 3, { 70, 44, 13 }, 11, { 71, 45, 13 } },
		{ 17, { 47, 21, 13 }, 4, { 48, 22, 13 } },
		{ 9, { 39, 13, 13 }, 16, { 40, 14, 13 } },
	},
	{
		{ 3, { 135, 107, 14 }, 5, { 136, 108, 14 } },
		{ 3, { 67, 41, 13 }, 13, { 68, 42, 13 } },
		{ 15, { 54, 24, 15 }, 5, { 55, 25, 15 } },
		{ 15, { 43, 15, 14 }, 10, { 44, 16, 14 } },
	},
	{
		{ 4, { 144, 116, 14 }, 4, { 145, 117, 14 } },
		{ 17, { 68, 42, 13 } },
		{ 17, { 50, 22, 14 }, 6, { 51, 23, 14 } },
		{ 19, { 46, 16, 15 }, 6, { 47, 17, 15 } },
	},
	{
		{ 2, { 139, 111, 14 }, 7, { 140, 112, 14 } },
		{ 17, { 74, 46, 14 } },
		{ 7, { 54, 24, 15 }, 16, { 55, 25, 15 } },
		{ 34, { 37, 13, 12 } },
	},
	{
		{ 4, { 151, 121, 15 }, 5, { 152, 122, 15 } },
		{ 4, { 75, 47, 14 }, 14, { 76, 48, 14 } },
		{ 11, { 54, 24, 15 }, 14, { 55, 25, 15 } },
		{ 16, { 45, 15, 15 }, 14, { 46, 16, 15 } },
	},
	{
		{ 6, { 147, 117, 15 }, 4, { 148, 118, 15 } },
		{ 6, { 73, 45, 14 }, 14, { 74, 46, 14 } },
		{ 11, { 54, 24, 15 }, 16, { 55, 25, 15 } },
		{ 30, { 46, 16, 15 }, 2, { 47, 17, 15 } },
	},
	{
		{ 8, { 132, 106, 13 }, 4, { 133, 107, 13 } },
		{ 8, { 75, 47, 14 }, 13, { 76, 48, 14 } },
		{ 7, { 54, 24, 15 }, 22, { 55, 25, 15 } },
		{ 22, { 45, 15, 15 }, 13, { 46, 16, 15 } },
	},
	{
		{ 10, { 142, 114, 14 }, 2, { 143, 115, 14 } },
		{ 19, { 74, 46, 14 }, 4, { 75, 47, 14 } },
		{ 28, { 50, 22, 14 }, 6, { 51, 23, 14 } },
		{ 33, { 46, 16, 15 }, 4, { 47, 17, 15 } },
	},
	{
		{ 8, { 152, 122, 15 }, 4, { 153, 123, 15 } },
		{ 22, { 73, 45, 14 }, 3, { 74, 46, 14 } },
		{ 8, { 53, 23, 15 }, 26, { 54, 24, 15 } },
		{ 12, { 45, 15, 15 }, 28, { 46, 16, 15 } },
	},
	{
		{ 3, { 147, 117, 15 }, 10, { 148, 118, 15 } },
		{ 3, { 73, 45, 14 }, 23, { 74, 46, 14 } },
		{ 4, { 54, 24, 15 }, 31, { 55, 25, 15 } },
		{ 11, { 45, 15, 15 }, 31, { 46, 16, 15 } },
	},
	{
		{ 7, { 146, 116, 15 }, 7, { 147, 117, 15 } },
		{ 21, { 73, 45, 14 }, 7, { 74, 46, 14 } },
		{ 1, { 53, 23, 15 }, 37, { 54, 24, 15 } },
		{ 19, { 45, 15, 15 }, 26, { 46, 16, 15 } },
	},
	{
		{ 5, { 145, 115, 15 }, 10, { 146, 116, 15 } },
		{ 19, { 75, 47, 14 }, 10, { 76, 48, 14 } },
		{ 15, { 54, 24, 15 }, 25, { 55, 25, 15 } },
		{ 23, { 45, 15, 15 }, 25, { 46, 16, 15 } },
	},
	{
		{ 13, { 145, 115, 15 }, 3, { 146, 116, 15 } },
		{ 2, { 74, 46, 14 }, 29, { 75, 47, 14 } },
		{ 42, { 54, 24, 15 }, 1, { 55, 25, 15 } },
		{ 23, { 45, 15, 15 }, 28, { 46, 16, 15 } },
	},
	{
		{ 17, { 145, 115, 15 } },
		{ 10, { 74, 46, 14 }, 23, { 75, 47, 14 } },
		{ 10, { 54, 24, 15 }, 35, { 55, 25, 15 } },
		{ 19, { 45, 15, 15 }, 35, { 46, 16, 15 } },
	},
	{
		{ 17, { 145, 115, 15 }, 1, { 146, 116, 15 } },
		{ 14, { 74, 46, 14 }, 21, { 75, 47, 14 } },
		{ 29, { 54, 24, 15 }, 19, { 55, 25, 15 } },
		{ 11, { 45, 15, 15 }, 46, { 46, 16, 15 } },
	},
	{
		{ 13, { 145, 115, 15 }, 6, { 146, 116, 15 } },
		{ 14, { 74, 46, 14 }, 23, { 75, 47, 14 } },
		{ 44, { 54, 24, 15 }, 7, { 55, 25, 15 } },
		{ 59, { 46, 16, 15 }, 1, { 47, 17, 15 } },
	},
	{
		{ 12, { 151, 121, 15 }, 7, { 152, 122, 15 } },
		{ 12, { 75, 47, 14 }, 26, { 76, 48, 14 } },
		{ 39, { 54, 24, 15 }, 14, { 55, 25, 15 } },
		{ 22, { 45, 15, 15 }, 41, { 46, 16, 15 } },
	},
	{
		{ 6, { 151, 121, 15 }, 14, { 152, 122, 15 } },
		{ 6, { 75, 47, 14 }, 34, { 76, 48, 14 } },
		{ 46, { 54, 24, 15 }, 10, { 55, 25, 15 } },
		{ 2, { 45, 15, 15 }, 64, { 46, 16, 15 } },
	},
	{
		{ 17, { 152, 122, 15 }, 4, { 153, 123, 15 } },
		{ 29, { 74, 46, 14 }, 14, { 75, 47, 14 } },
		{ 49, { 54, 24, 15 }, 10, { 55, 25, 15 } },
		{ 24, { 45, 15, 15 }, 46, { 46, 16, 15 } },
	},
	{
		{ 4, { 152, 122, 15 }, 18, { 153, 123, 15 } },
		{ 13, { 74, 46, 14 }, 32, { 75, 47, 14 } },
		{ 48, { 54, 24, 15 }, 14, { 55, 25, 15 } },
		{ 42, { 45, 15, 15 }, 32, { 46, 16, 15 } },
	},
	{
		{ 20, { 147, 117, 15 }, 4, { 148, 118, 15 } },
		{ 40, { 75, 47, 14 }, 7, { 76, 48, 14 } },
		{ 43, { 54, 24, 15 }, 22, { 55, 25, 15 } },
		{ 10, { 45, 15, 15 }, 67, { 46, 16, 15 } },
	},
	{
		{ 19, { 148, 118, 15 }, 6, { 149, 119, 15 } },
		{ 18, { 75, 47, 14 }, 31, { 76, 48, 14 } },
		{ 34, { 54, 24, 15 }, 34, { 55, 25, 15 } },
		{ 20, { 45, 15, 15 }, 61, { 46, 16, 15 } },
	},
}

local remainder = {
	0, 7, 7, 7, 7, 7, 0, 0, 0, 0,
	0, 0, 0, 3, 3, 3, 3, 3, 3, 3,
	4, 4, 4, 4, 4, 4, 4, 3, 3, 3,
	3, 3, 3, 3, 0, 0, 0, 0, 0, 0,
}

local function arrange_codewords_and_calculate_ec(versionEclevel, key, text)
	if type(text) == "table" then
		local text2 = ""
		for i = 1, #text do
			text2 ..= binary(text[i], 8)
		end
		text = text2
	end

	local entry = list3[versionEclevel][key]

	local texts = {}
	local tmp_strs = {}
	local count = 1
	local sum = 0
	local sum2 = 0
	for i = 1, #entry / 2 do
		for _ = 1, entry[i * 2 - 1] do
			local entry2 = entry[i * 2][2]
			local difference = entry[i * 2][1] - entry[i * 2][2]
			sum2 += difference * 8
			texts[#texts + 1] = string.sub(text, sum * 8 + 1, (sum + entry2) * 8)
			tmp_tab = calculate_error_correction(texts[#texts], difference)
			tmp_str = ""
			for j = 1, #tmp_tab do
				tmp_str ..= binary(tmp_tab[j], 8)
			end
			tmp_strs[#tmp_strs + 1] = tmp_str
			sum += entry2
			count += 1
		end
	end
	local text2 = ""
	local pos = 1
	repeat
		for i = 1, #texts do
			if pos < #texts[i] then
				text2 ..= string.sub(texts[i], pos, pos + 7)
			end
		end
		pos += 8
	until #text2 == #text

	local text3 = ""
	local pos2 = 1
	repeat
		for i = 1, #tmp_strs do
			if pos2 < #tmp_strs[i] then
				text3 ..= string.sub(tmp_strs[i], pos2, pos2 + 7)
			end
		end
		pos2 += 8
	until #text3 == sum2
	return text2 .. text3
end

local function add_position_detection_patterns(list)
	local len = #list

	for i = 1, 8 do
		for j = 1, 8 do
			list[i][j] = -2
			list[len - 8 + i][j] = -2
			list[i][len - 8 + j] = -2
		end
	end

	for i = 1, 7 do
		list[1][i] = 2
		list[7][i] = 2
		list[i][1] = 2
		list[i][7] = 2

		list[len][i] = 2
		list[len - 6][i] = 2
		list[len - i + 1][1] = 2
		list[len - i + 1][7] = 2

		list[1][len - i + 1] = 2
		list[7][len - i + 1] = 2
		list[i][len - 6] = 2
		list[i][len] = 2
	end

	for i = 1, 3 do
		for j = 1, 3 do
			list[j + 2][i + 2] = 2

			list[len - j - 1][i + 2] = 2

			list[j + 2][len - i - 1] = 2
		end
	end
end

local function add_timing_pattern(list)
	local key = 7
	local start = 9
	for i = start, #list - 8 do
		if math.fmod(i, 2) == 1 then
			list[i][key] = 2
		else
			list[i][key] = -2
		end
	end
	for i = start, #list - 8 do
		if math.fmod(i, 2) == 1 then
			list[key][i] = 2
		else
			list[key][i] = -2
		end
	end
end

local list4 = {
	{}, { 6, 18 }, { 6, 22 }, { 6, 26 }, { 6, 30 }, { 6, 34 },
	{ 6, 22, 38 }, { 6, 24, 42 }, { 6, 26, 46 }, { 6, 28, 50 }, { 6, 30, 54 }, { 6, 32, 58 }, { 6, 34, 62 },
	{ 6, 26, 46, 66 }, { 6, 26, 48, 70 }, { 6, 26, 50, 74 }, { 6, 30, 54, 78 }, { 6, 30, 56, 82 }, { 6, 30, 58, 86 },
	{ 6, 34, 62, 90 },
	{ 6, 28, 50, 72, 94 }, { 6, 26, 50, 74, 98 }, { 6, 30, 54, 78, 102 }, { 6, 28, 54, 80, 106 },
	{ 6, 32, 58, 84, 110 }, { 6, 30, 58, 86, 114 }, { 6, 34, 62, 90, 118 },
	{ 6, 26, 50, 74, 98, 122 }, { 6, 30, 54, 78, 102, 126 }, { 6, 26, 52, 78, 104, 130 }, { 6, 30, 56, 82, 108, 134 },
	{ 6, 34, 60, 86, 112, 138 }, { 6, 30, 58, 86, 114, 142 }, { 6, 34, 62, 90, 118, 146 },
	{ 6, 30, 54, 78, 102, 126, 150 }, { 6, 24, 50, 76, 102, 128, 154 }, { 6, 28, 54, 80, 106, 132, 158 },
	{ 6, 32, 58, 84, 110, 136, 162 }, { 6, 26, 54, 82, 110, 138, 166 }, { 6, 30, 58, 86, 114, 142, 170 },
}

local function add_alignment_pattern(list)
	local index = (#list - 17) / 4
	local item = list4[index]

	for i = 1, #item do
		for j = 1, #item do
			if (i ~= 1 or j ~= 1) and (i ~= #item or j ~= 1) and (i ~= 1 or j ~= #item) then
				local v = item[i] + 1
				local v2 = item[j] + 1
				list[v][v2] = 2
				list[v + 1][v2] = -2
				list[v - 1][v2] = -2
				list[v + 2][v2] = 2
				list[v - 2][v2] = 2
				list[v][v2 - 2] = 2
				list[v + 1][v2 - 2] = 2
				list[v - 1][v2 - 2] = 2
				list[v + 2][v2 - 2] = 2
				list[v - 2][v2 - 2] = 2
				list[v][v2 + 2] = 2
				list[v + 1][v2 + 2] = 2
				list[v - 1][v2 + 2] = 2
				list[v + 2][v2 + 2] = 2
				list[v - 2][v2 + 2] = 2

				list[v][v2 - 1] = -2
				list[v + 1][v2 - 1] = -2
				list[v - 1][v2 - 1] = -2
				list[v + 2][v2 - 1] = 2
				list[v - 2][v2 - 1] = 2
				list[v][v2 + 1] = -2
				list[v + 1][v2 + 1] = -2
				list[v - 1][v2 + 1] = -2
				list[v + 2][v2 + 1] = 2
				list[v - 2][v2 + 1] = 2
			end
		end
	end
end

local list5 = {
	{
		[-1] = "111111111111111",
		[0] = "111011111000100",
		"111001011110011",
		"111110110101010",
		"111100010011101",
		"110011000101111",
		"110001100011000",
		"110110001000001",
		"110100101110110",
	},
	{
		[-1] = "111111111111111",
		[0] = "101010000010010",
		"101000100100101",
		"101111001111100",
		"101101101001011",
		"100010111111001",
		"100000011001110",
		"100111110010111",
		"100101010100000",
	},
	{
		[-1] = "111111111111111",
		[0] = "011010101011111",
		"011000001101000",
		"011111100110001",
		"011101000000110",
		"010010010110100",
		"010000110000011",
		"010111011011010",
		"010101111101101",
	},
	{
		[-1] = "111111111111111",
		[0] = "001011010001001",
		"001001110111110",
		"001110011100111",
		"001100111010000",
		"000011101100010",
		"000001001010101",
		"000110100001100",
		"000100000111011",
	},
}

local function add_typeinfo_to_matrix(list, key, key2)
	local text = list5[key][key2]

	for i = 1, 7 do
		local char = string.sub(text, i, i)
		fill_matrix_position(list, char, 9, #list - i + 1) -- inferred equivalent call
	end
	for i = 8, 9 do
		local char = string.sub(text, i, i)
		fill_matrix_position(list, char, 9, 17 - i) -- inferred equivalent call
	end

	for i = 10, 15 do
		local char = string.sub(text, i, i)
		fill_matrix_position(list, char, 9, 16 - i) -- inferred equivalent call
	end

	for i = 1, 6 do
		local char = string.sub(text, i, i)
		fill_matrix_position(list, char, i, 9) -- inferred equivalent call
	end

	local char = string.sub(text, 7, 7)
	fill_matrix_position(list, char, 8, 9) -- inferred equivalent call

	for i = 8, 15 do
		local char2 = string.sub(text, i, i)
		fill_matrix_position(list, char2, #list - 15 + i, 9) -- inferred equivalent call
	end
end

local texts = {
	"001010010011111000", "001111011010000100", "100110010101100100", "110010110010010100",
	"011011111101110100", "010001101110001100", "111000100001101100", "101100000110011100", "000101001001111100",
	"000111101101000010", "101110100010100010", "111010000101010010", "010011001010110010", "011001011001001010",
	"110000010110101010", "100100110001011010", "001101111110111010", "001000110111000110", "100001111000100110",
	"110101011111010110", "011100010000110110", "010110000011001110", "111111001100101110", "101011101011011110",
	"000010100100111110", "101010111001000001", "000011110110100001", "010111010001010001", "111110011110110001",
	"110100001101001001", "011101000010101001", "001001100101011001", "100000101010111001", "100101100011000101",
}

local function add_version_information(list, p: number)
	if p < 7 then return end
	local _ = #list
	local text = texts[p - 6]

	local v = #list - 10
	local v2 = 1
	for i = 1, #text do
		local char = string.sub(text, i, i)
		fill_matrix_position(list, char, v + math.fmod(i - 1, 3), v2 + math.floor((i - 1) / 3)) -- inferred equivalent call
	end

	local v3 = 1
	local v4 = #list - 10
	for i = 1, #text do
		local char = string.sub(text, i, i)
		fill_matrix_position(list, char, v3 + math.floor((i - 1) / 3), v4 + math.fmod(i - 1, 3)) -- inferred equivalent call
	end
end

local function prepare_matrix_with_mask(p, p2, p3)
	local result = {}

	local count = p * 4 + 17
	for i = 1, count do
		result[i] = {}
		for j = 1, count do
			result[i][j] = 0
		end
	end
	add_position_detection_patterns(result)
	add_timing_pattern(result)
	add_version_information(result, p)

	result[9][count - 7] = 2
	add_alignment_pattern(result)
	add_typeinfo_to_matrix(result, p2, p3)
	return result
end

local function get_pixel_with_mask(x, y, p: number, char): number
	y -= 1
	p -= 1
	local flag = false

	if x == -1 then
	elseif x == 0 then
		if math.fmod(y + p, 2) == 0 then flag = true end
	elseif x == 1 then
		if math.fmod(p, 2) == 0 then flag = true end
	elseif x == 2 then
		if math.fmod(y, 3) == 0 then flag = true end
	elseif x == 3 then
		if math.fmod(y + p, 3) == 0 then flag = true end
	elseif x == 4 then
		if math.fmod(math.floor(p / 2) + math.floor(y / 3), 2) == 0 then flag = true end
	elseif x == 5 then
		if math.fmod(y * p, 2) + math.fmod(y * p, 3) == 0 then flag = true end
	elseif x == 6 then
		if math.fmod(math.fmod(y * p, 2) + math.fmod(y * p, 3), 2) == 0 then flag = true end
	elseif x == 7 then
		if math.fmod(math.fmod(y * p, 3) + math.fmod(y + p, 2), 2) == 0 then flag = true end
	else
		assert(false, "This can't happen (mask must be <= 7)")
	end
	if flag then
		return 1 - tonumber(char) * 2
	end

	return tonumber(char) * 2 + -1
end

local function get_next_free_positions(list, key: number, key2, kind: string, text)
	local result = {}
	local count = 1
	local kind2 = "right"
	while count <= #text do
		if kind2 == "right" and list[key][key2] == 0 then
			result[#result + 1] = { key, key2 }
			kind2 = "left"
			count += 1
		elseif kind2 == "left" and list[key - 1][key2] == 0 then
			result[#result + 1] = { key - 1, key2 }
			kind2 = "right"
			count += 1
			if kind == "up" then
				key2 -= 1
			else
				key2 += 1
			end
		elseif kind2 == "right" and list[key - 1][key2] == 0 then
			result[#result + 1] = { key - 1, key2 }
			count += 1
			if kind == "up" then
				key2 -= 1
			else
				key2 += 1
			end
		elseif kind == "up" then
			key2 -= 1
		else
			key2 += 1
		end

		if key2 < 1 or key2 > #list then
			key -= 2

			if key == 7 then key = 6 end
			if kind == "up" then
				kind = "down"
				key2 = 1
			else
				kind = "up"
				key2 = #list
			end
		end
	end
	return result, key, key2, kind
end

local function add_data_to_matrix(list, text, p) -- 1 equivalent call inferred from this helper
	size = #list
	local nextFreePositions
	local entry, entry2, pixel
	local v = "up"
	local count = 0
	local size2 = size
	local size = size
	string.gsub(text, ".?.?.?.?.?.?.?.?", function(text)
		count += 1
		nextFreePositions, size2, size, v = get_next_free_positions(list, size2, size, v, text, p)
		for i = 1, #text do
			entry = nextFreePositions[i][1]
			entry2 = nextFreePositions[i][2]
			pixel = get_pixel_with_mask(p, entry, entry2, string.sub(text, i, i))
			if debugging then
				list[entry][entry2] = pixel * (i + 10)
			else
				list[entry][entry2] = pixel
			end
		end
	end)
end

local function calculate_penalty(list)
	local sum, sum2, sum3 = 0, 0, 0
	local len = #list

	local count = 0

	for i = 1, len do
		local count2 = 0
		local lastValue
		for j = 1, len do
			if list[i][j] > 0 then
				count += 1
			end

			local flag = list[i][j] < 0
			if lastValue == flag then
				count2 += 1
			else
				if count2 >= 5 then
					sum = sum + count2 - 2
				end
				count2 = 1
			end
			lastValue = flag
		end
		if count2 >= 5 then
			sum = sum + count2 - 2
		end
	end

	for i = 1, len do
		local count2 = 0
		local lastValue
		for j = 1, len do
			local flag = list[j][i] < 0
			if lastValue == flag then
				count2 += 1
			else
				if count2 >= 5 then
					sum = sum + count2 - 2
				end
				count2 = 1
			end
			lastValue = flag
		end
		if count2 >= 5 then
			sum = sum + count2 - 2
		end
	end

	for i = 1, len do
		for j = 1, len do
			if
				j < len - 1
				and i < len - 1
				and (
					list[i][j] < 0 and list[i + 1][j] < 0 and list[i][j + 1] < 0 and list[i + 1][j + 1] < 0
					or list[i][j] > 0 and list[i + 1][j] > 0 and list[i][j + 1] > 0 and list[i + 1][j + 1] > 0
				)
			then
				sum2 += 3
			end

			if
				j + 6 < len
				and list[i][j] > 0
				and list[i][j + 1] < 0
				and list[i][j + 2] > 0
				and list[i][j + 3] > 0
				and list[i][j + 4] > 0
				and list[i][j + 5] < 0
				and list[i][j + 6] > 0
				and (
					j + 10 < len
					and list[i][j + 7] < 0
					and list[i][j + 8] < 0
					and list[i][j + 9] < 0
					and list[i][j + 10] < 0
					or j - 4 >= 1
						and list[i][j - 1] < 0
						and list[i][j - 2] < 0
						and list[i][j - 3] < 0
						and list[i][j - 4] < 0
				)
			then
				sum3 += 40
			end
			if
				i + 6 <= len
				and list[i][j] > 0
				and list[i + 1][j] < 0
				and list[i + 2][j] > 0
				and list[i + 3][j] > 0
				and list[i + 4][j] > 0
				and list[i + 5][j] < 0
				and list[i + 6][j] > 0
				and (
					i + 10 <= len
					and list[i + 7][j] < 0
					and list[i + 8][j] < 0
					and list[i + 9][j] < 0
					and list[i + 10][j] < 0
					or i - 4 >= 1
						and list[i - 1][j] < 0
						and list[i - 2][j] < 0
						and list[i - 3][j] < 0
						and list[i - 4][j] < 0
				)
			then
				sum3 += 40
			end
		end
	end

	local ratio = count / (len * len)
	local v = math.floor(math.abs(ratio * 100 - 50)) * 2
	return sum + sum2 + sum3 + v
end

local function get_matrix_and_penalty(p, p2, text, p3) -- 2 equivalent calls inferred from this helper
	local result = prepare_matrix_with_mask(p, p2, p3)
	add_data_to_matrix(result, text, p3) -- inferred equivalent call
	local penalty = calculate_penalty(result)
	return result, penalty
end

local function get_matrix_with_lowest_penalty(versionEclevel, p, text)
	local matrixAndPenalty, v = get_matrix_and_penalty(versionEclevel, p, text, 0) -- inferred equivalent call

	for i = 1, 7 do
		local matrixAndPenalty2, penalty = get_matrix_and_penalty(versionEclevel, p, text, i) -- inferred equivalent call

		if penalty < v then
			matrixAndPenalty = matrixAndPenalty2
			v = penalty
		end
	end
	return matrixAndPenalty
end

local function qrcode(list, p, _)
	local versionEclevel, text, v, length
	versionEclevel, p, text, v, length = get_version_eclevel_mode_bistringlength(list, p) -- inferred equivalent call
	text ..= length
	text ..= encode_data(list, v) -- inferred equivalent call
	text = add_pad_data(versionEclevel, p, text)
	local text2 = arrange_codewords_and_calculate_ec(versionEclevel, p, text)
	if math.fmod(#text2, 8) ~= 0 then
		return
			false,
			string.format("Arranged data %% 8 != 0: data length = %d, mod 8 = %d", #text2, math.fmod(#text2, 8))
	end
	text2 ..= string.rep("0", remainder[versionEclevel])
	local matrix = get_matrix_with_lowest_penalty(versionEclevel, p, text2)
	return true, matrix
end

return {
	encode_string_numeric = encode_string_numeric,
	encode_string_ascii = encode_string_ascii,
	qrcode = qrcode,
	binary = binary,
	get_mode = get_mode,
	get_length = get_length,
	add_pad_data = add_pad_data,
	get_generator_polynominal_adjusted = get_generator_polynominal_adjusted,
	get_pixel_with_mask = get_pixel_with_mask,
	get_version_eclevel_mode_bistringlength = get_version_eclevel_mode_bistringlength,
	remainder = remainder,
	arrange_codewords_and_calculate_ec = arrange_codewords_and_calculate_ec,
	calculate_error_correction = calculate_error_correction,
	convert_bitstring_to_bytes = convert_bitstring_to_bytes,
	bit_xor = bit_xor,
}