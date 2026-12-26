-- 3 of 3 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local equalObjects = require(script.Parent.Parent.equalObjects)

local function equalsDeepOneWay(object, comparison): boolean
	if type(object) == "table" and type(comparison) == "table" then
		for k, object2 in pairs(object) do
			if not equalsDeepOneWay(object2, comparison[k]) then
				return false
			end
		end
	elseif object ~= comparison then
		return false
	end

	return true
end

local function equalsDeep(...): boolean
	if equalObjects(...) then
		return true
	end

	local argc = select("#", ...)

	for i = 1, argc do
		local dictionary = select(i, ...)

		for j = 1, argc do
			if j ~= i and not equalsDeepOneWay(dictionary, select(j, ...)) then
				return false
			end
		end
	end

	return true
end

return equalsDeep