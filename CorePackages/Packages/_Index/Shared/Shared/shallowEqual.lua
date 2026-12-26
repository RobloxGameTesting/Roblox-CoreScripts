-- 2 of 2 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local is = require(script.Parent.objectIs)

local function shallowEqual(objA, objB): boolean
	if is(objA, objB) then
		return true
	end

	if typeof(objA) ~= "table" or objA == nil or typeof(objB) ~= "table" or objB == nil then
		return false
	end

	for key, value in objA do
		if not is(objB[key], value) then
			return false
		end
	end

	for key, value in objB do
		if not is(objA[key], value) then
			return false
		end
	end

	return true
end

return shallowEqual