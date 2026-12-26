--!native
local dict = {}
local list = {}

for i = 1, 64 do
	local v = i - 1
	local byte = string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i)

	dict[v] = byte
	list[byte] = v
end

list[61] = 0

local function buildStringFromCodes(list): string
	local texts = {}

	for i = 1, #list, 4096 do
		table.insert(texts, string.char(unpack(list, i, math.min(i + 4096 - 1, #list))))
	end

	return table.concat(texts, "")
end

local function encode(text: string)
	local len = #text
	local count = math.ceil(len / 3) * 4

	local remainder = len % 3

	if remainder == 0 then
		text ..= "\0"
	end

	local list = table.create(count, 0)

	for i = 0, count / 4 - (remainder == 0 and 1 or 2) do
		local length = i * 3 + 1
		local v = i * 4 + 1

		local bits = bit32.rshift(string.unpack(">J", text, length), 8)

		list[v] = dict[bit32.rshift(bits, 18)]
		list[v + 1] = dict[bit32.band(bit32.rshift(bits, 12), 0x3F)]
		list[v + 2] = dict[bit32.band(bit32.rshift(bits, 6), 0x3F)]
		list[v + 3] = dict[bit32.band(bits, 0x3F)]
	end

	if remainder == 1 then
		local byte = string.byte(text, len)

		list[count - 3] = dict[bit32.rshift(byte, 2)]
		list[count - 2] = dict[bit32.band(bit32.lshift(byte, 4), 0x3F)]
		list[count - 1] = 61
		list[count] = 61
	elseif remainder == 2 then
		local result = string.unpack(">H", text, len - 1)

		list[count - 3] = dict[bit32.rshift(result, 10)]
		list[count - 2] = dict[bit32.band(bit32.rshift(result, 4), 0x3F)]
		list[count - 1] = dict[bit32.band(bit32.lshift(result, 2), 0x3F)]
		list[count] = 61
	end

	return buildStringFromCodes(list)
end

local function decode(text: string)
	local len = #text
	local v = math.ceil(len / 4) * 3

	local v2 = 0
	if string.byte(text, len - 1) == 61 then
		v2 = 2
	elseif string.byte(text, len) == 61 then
		v2 = 1
	end

	local list2 = table.create(v - v2, 0)

	for i = 0, v / 3 - 1 do
		local i2 = i * 4 + 1
		local v3 = i * 3 + 1

		local byte, byte2, byte3, byte4 = string.byte(text, i2, i2 + 3)

		local bits = bit32.bor(
			bit32.lshift(list[byte], 18),
			bit32.lshift(list[byte2], 12),
			bit32.lshift(list[byte3], 6),
			list[byte4]
		)

		list2[v3] = bit32.rshift(bits, 16)
		list2[v3 + 1] = bit32.band(bit32.rshift(bits, 8), 0xFF)
		list2[v3 + 2] = bit32.band(bits, 0xFF)
	end

	if v2 >= 1 then
		list2[v] = nil

		if v2 >= 2 then
			list2[v - 1] = nil
		end
	end

	return buildStringFromCodes(list2)
end

return {
	encode = encode,
	decode = decode,
}