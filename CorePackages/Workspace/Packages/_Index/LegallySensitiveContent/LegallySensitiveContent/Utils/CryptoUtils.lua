local function textEncode(text: string) -- 1 equivalent call inferred from this helper
	local result = {}

	for i = 1, #text do
		local byte = string.byte(text, i)
		table.insert(result, byte)
	end

	return result
end

local function imul32(a: number, b: number): number -- 1 equivalent call inferred from this helper
	local bits = bit32.rshift(a, 16)
	local bits2 = bit32.band(a, 0xFFFF)
	local bits3 = bit32.rshift(b, 16)
	local bits4 = bit32.band(b, 0xFFFF)

	local v = bits2 * bits4
	local sum = bits * bits4 + bits2 * bits3

	v += bit32.lshift(bit32.band(sum, 0xFFFF), 16)
	local _ = bit32.rshift(sum, 16)

	return bit32.band(v, 0xFFFFFFFF)
end

local function hashStringWithFnv1a32(text: string): string
	local result = textEncode(text) -- inferred equivalent call
	local v = 2166136261
	for _, item in ipairs(result) do
		v = bit32.bxor(v, item)
		v = imul32(v, 16777619) -- inferred equivalent call
	end

	return string.format("%08x", v)
end

return {
	textEncode = textEncode,
	hashStringWithFnv1a32 = hashStringWithFnv1a32,
}