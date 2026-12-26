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

function Base64.MakeDecoder(value: string?, value2: string?, value3: string?)
	local decoder = {}
	for k, key in pairs(Base64.MakeEncoder(value, value2, value3)) do
		decoder[key] = k
	end
	return decoder
end

local encoder = Base64.MakeEncoder()
local decoder = Base64.MakeDecoder()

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

function Base64.EncodeUrl(text: string, flag: boolean?)
	local encoded = Base64.Encode(text, nil, flag)
	return Base64.ToUrlSafeBase64(encoded)
end

function Base64.Decode(base64: string, p, flag: boolean?): string
	local v = p or decoder
	local foundKey, foundKey2
	for k, v2 in pairs(v) do
		if v2 == 62 then
			foundKey = k
		elseif v2 == 63 then
			foundKey2 = k
		end
	end
	local text = ("[^%%w%%%s%%%s%%=]"):format(char(foundKey), char(foundKey2))
	base64 = base64:gsub(text, "")

	local list = {}
	local list2 = {}
	local index = 1
	local len = #base64
	local v2 = if base64:sub(-2) == "==" then 2 elseif base64:sub(-1) == "=" then 1 else 0
	for i = 1, if v2 > 0 then len - 4 else len, 4 do
		local v3, v4, v5, v6 = base64:byte(i, i + 3)
		local v7

		if flag then
			local index2 = v3 * 16777216 + v4 * 65536 + v5 * 256 + v6
			v7 = list[index2]
			if not v7 then
				local sum = v[v3] * 262144 + v[v4] * 4096 + v[v5] * 64 + v[v6]
				v7 = char(extract(sum, 16, 8), extract(sum, 8, 8), extract(sum, 0, 8))
				list[index2] = v7
			end
		else
			local sum = v[v3] * 262144 + v[v4] * 4096 + v[v5] * 64 + v[v6]
			v7 = char(extract(sum, 16, 8), extract(sum, 8, 8), extract(sum, 0, 8))
		end
		list2[index] = v7
		index += 1
	end
	if v2 == 1 then
		local key, key2, key3 = base64:byte(len - 3, len - 1)
		local sum = v[key] * 262144 + v[key2] * 4096 + v[key3] * 64
		list2[index] = char(extract(sum, 16, 8), extract(sum, 8, 8))
	elseif v2 == 2 then
		local key, key2 = base64:byte(len - 3, len - 2)
		local sum = v[key] * 262144 + v[key2] * 4096
		list2[index] = char(extract(sum, 16, 8))
	end
	return concat(list2)
end

function Base64.DecodeUrl(text: string, flag: boolean?)
	local base64 = Base64.FromUrlSafeBase64(text)
	return Base64.Decode(base64, nil, flag)
end

function Base64.ToUrlSafeBase64(text: string)
	text = string.gsub(text, "+", "-")
	text = string.gsub(text, "/", "_")
	text = string.gsub(text, "=", "")
	return text
end

function Base64.FromUrlSafeBase64(text: string)
	text = text:gsub("[^%w%-_]", "")

	local count = (4 - #text % 4) % 4
	text ..= string.rep("=", count)
	text = string.gsub(text, "_", "/")
	text = string.gsub(text, "-", "+")
	return text
end

return Base64