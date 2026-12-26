-- 3 of 3 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local PackedValues = {}

local function pack(...)
	if select("#", ...) == 1 then
		return (...)
	end
	return setmetatable(table.pack(...), PackedValues)
end

local function unpack(packed)
	if type(packed) == "table" and rawequal(getmetatable(packed), PackedValues) then
		return table.unpack(packed, 1, packed.n)
	end
	return packed
end

return {
	pack = pack,
	unpack = unpack,
}