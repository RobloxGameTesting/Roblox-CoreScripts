local getNumericalApplicationId = require(script.Parent.getNumericalApplicationId)

local function getRolloutEnabledForUser(callback, userId): boolean -- 1 equivalent call inferred from this helper
	local result = callback()
	local numericalApplicationId = getNumericalApplicationId(userId)

	if numericalApplicationId == nil then
		return result >= 100
	end

	local v = numericalApplicationId % 100 + 1
	return result >= v
end

return function(callback, p)
	local rolloutEnabled = getRolloutEnabledForUser(callback, p) -- inferred equivalent call
	return function()
		return rolloutEnabled
	end
end