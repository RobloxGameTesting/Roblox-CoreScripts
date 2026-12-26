-- 2 of 2 functions are the same as in String 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local String = script.Parent
local Packages = String.Parent
local Number = require(Packages.Number)

local NaN = Number.NaN

return function(str: string, index: number)
	if type(index) ~= "number" then
		index = 1
	end

	local length = string.len(str)
	if index < 1 or index > length then
		return NaN
	end

	local offset = utf8.offset(str, index)

	if offset == nil or length < offset then
		return NaN
	end

	local value = utf8.codepoint(str, offset, offset)

	if value == nil then
		return NaN
	end

	return value
end