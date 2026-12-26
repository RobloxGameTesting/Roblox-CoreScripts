local byte = string.byte

local Utf8 = { INVALID = -1 }

local function isContinuation(byte: number?): boolean -- 2 equivalent calls inferred from this helper
	return byte ~= nil and byte >= 128 and byte <= 191
end

local function decode(text: string, p: number)
	local byte2 = byte(text, p + 1)
	if byte2 < 128 then
		return byte2, 1
	end

	local v, v2, v3

	if byte2 >= 194 and byte2 <= 223 then
		v = 2
		v2 = byte2 - 192
		v3 = 128
	elseif byte2 >= 224 and byte2 <= 239 then
		v = 3
		v2 = byte2 - 224
		v3 = 2048
	elseif byte2 >= 240 and byte2 <= 244 then
		v = 4
		v2 = byte2 - 240
		v3 = 65536
	else
		return -1, 1
	end

	for i = 1, v - 1 do
		local byte3 = byte(text, p + 1 + i)
		if not isContinuation(byte3) then -- inferred equivalent call
			return -1, 1
		end
		v2 = v2 * 64 + (byte3 - 128)
	end

	if v2 < v3 or v2 > 1114111 or v2 >= 55296 and v2 <= 57343 then
		return -1, 1
	end
	return v2, v
end

function Utf8.codePointAt(text: string, p: number)
	return (decode(text, p))
end

function Utf8.codePointBefore(text: string, p: number)
	local v = p - 1
	while v > 0 and v > p - 4 and isContinuation(byte(text, v + 1)) do -- inferred equivalent call
		v -= 1
	end
	local v2, v3 = decode(text, v)
	if v + v3 ~= p then
		return -1
	end
	return v2
end

return Utf8