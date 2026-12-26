local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(universeId: string, ageRecommendationDetails)
	return {
		universeId = universeId,
		ageRecommendationDetails = ageRecommendationDetails,
	}
end)