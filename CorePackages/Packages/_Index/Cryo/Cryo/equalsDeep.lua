-- 3 of 3 functions are the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and take their names from there

local equalObjects = require(script.Parent.equalObjects)

local function compareDeep(a, b): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end

	for key, value in a do
		if not compareDeep(b[key], value) then
			return false
		end
	end

	for key, value in b do
		if not compareDeep(a[key], value) then
			return false
		end
	end

	return true
end

local function equalsDeep(...): boolean
	if equalObjects(...) then
		return true
	end

	local argCount = select("#", ...)
	local firstObject = select(1, ...)

	for i = 2, argCount do
		local object = select(i, ...)

		if not compareDeep(firstObject, object) then
			return false
		end
	end

	return true
end

return equalsDeep