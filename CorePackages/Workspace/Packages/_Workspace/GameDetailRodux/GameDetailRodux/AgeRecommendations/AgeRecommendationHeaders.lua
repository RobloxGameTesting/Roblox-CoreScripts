local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Cryo = require(parent.Cryo)
local SetAgeRecommendationHeaders = require(GameDetailRodux.AgeRecommendations.SetAgeRecommendationHeaders)

return function(options, data)
	options = options or {}

	if data.type == SetAgeRecommendationHeaders.name then
		options = Cryo.Dictionary.join(options, {
			headerDisplayName = data.headerDisplayName,
			headerDisplayNameShort = data.headerDisplayNameShort,
		})
	end

	return options
end