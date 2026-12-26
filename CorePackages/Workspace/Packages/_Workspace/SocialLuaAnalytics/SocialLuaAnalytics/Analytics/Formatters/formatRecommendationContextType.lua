local parent = script.Parent.Parent.Parent
local Enums = require(parent.Analytics.Enums)
local RecommendationContextTypes = Enums.RecommendationContextTypes

return function(value)
	if value == nil then
		return nil
	end

	local value2 = if type(value) == "string" then value else value.rawValue()
	local recommendationContextType = RecommendationContextTypes[value2]

	return if recommendationContextType then recommendationContextType.rawValue() else nil
end