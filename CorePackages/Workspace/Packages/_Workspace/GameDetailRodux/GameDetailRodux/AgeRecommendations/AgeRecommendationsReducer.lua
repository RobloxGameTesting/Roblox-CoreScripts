local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Cryo = require(parent.Cryo)
local SetAgeRecommendation = require(GameDetailRodux.AgeRecommendations.SetAgeRecommendation)

return function(options, data)
	options = options or {}

	if data.type == SetAgeRecommendation.name then
		local ageRecommendationDetails = data.ageRecommendationDetails
		options = Cryo.Dictionary.join(options, { [data.universeId] = ageRecommendationDetails })
	end

	return options
end