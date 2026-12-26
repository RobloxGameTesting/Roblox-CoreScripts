local Base64 = {}

function Base64.MakeEncoder(value: string?, value2: string?, value3: string?)
	local encoder = {}
	for k, v in pairs({
		[0] = "A", "B",

		"C",
		"D",
		"E",
		"F",
		"G",
		"H",
		"I",
		"J",
		"K",
		"L",
		"M",
		"N",
		"O",
		"P",
		"Q",
		"R",
		"S",
		"T",
		"U",
		"V",
		"W",
		"X",
		"Y",
		"Z",
		"a",
		"b",
		"c",
		"d",
		"e",
		"f",
		"g",
		"h",
		"i",
		"j",
		"k",
		"l",
		"m",
		"n",
		"o",
		"p",
		"q",
		"r",
		"s",
		"t",
		"u",
		"v",
		"w",
		"x",
		"y",
		"z",
		"0",
		"1",
		"2",
		"3",
		"4",
		"5",
		"6",
		"7",
		"8",
		"9",
		value or "+",
		value2 or "/",
		value3 or "=",
	}) do
		encoder[k] = v:byte()
	end
	return encoder
end

local encoder = Base64.MakeEncoder()

local char = string.char
local concat = table.concat
local extract = bit32.extract

function Base64.Encode(text: string, p, flag: boolean?): string
	local v = p or encoder
	local list = {}
	local index = 1
	local len = #text
	local remainder = len % 3
	local dict = {}

	for i = 1, len - remainder, 3 do
		local v2, v3, v4 = text:byte(i, i + 2)
		local sum = v2 * 65536 + v3 * 256 + v4
		local v5

		if flag then
			v5 = dict[sum]
			if not v5 then
				v5 = char(
					v[extract(sum, 18, 6)],
					v[extract(sum, 12, 6)],
					v[extract(sum, 6, 6)],
					v[extract(sum, 0, 6)]
				)

				dict[sum] = v5
			end
		else
			v5 = char(
				v[extract(sum, 18, 6)],
				v[extract(sum, 12, 6)],
				v[extract(sum, 6, 6)],
				v[extract(sum, 0, 6)]
			)
		end

		list[index] = v5
		index += 1
	end
	if remainder == 2 then
		local v2, v3 = text:byte(len - 1, len)
		local sum = v2 * 65536 + v3 * 256
		list[index] = char(
			v[extract(sum, 18, 6)],
			v[extract(sum, 12, 6)],
			v[extract(sum, 6, 6)],
			v[64]
		)
	elseif remainder == 1 then
		local result = text:byte(len)
		local v2 = result * 65536
		list[index] = char(v[extract(v2, 18, 6)], v[extract(v2, 12, 6)], v[64], v[64])
	end
	return concat(list)
end

return Base64