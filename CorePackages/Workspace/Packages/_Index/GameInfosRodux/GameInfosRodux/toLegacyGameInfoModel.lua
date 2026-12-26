local GameInfosRodux = script:FindFirstAncestor("GameInfosRodux")
local parent = GameInfosRodux.Parent

local DataHydration = require(parent.DataHydration)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function toLegacyGameInfoModel(data)
	local creator = data.creator

	return {
		universeId = data.universeId,
		placeId = data.rootPlaceId,
		name = data.name,
		playerCount = data.playerCount,
		contentMaturity = data.contentMaturity,
		minimumAge = data.gameMinimumAge,
		ageRecommendationDisplayName = data.gameAgeDisplayName,
		creatorId = if creator then creator.id else nil,
		creatorName = if creator then creator.name else nil,
	}
end

return toLegacyGameInfoModel