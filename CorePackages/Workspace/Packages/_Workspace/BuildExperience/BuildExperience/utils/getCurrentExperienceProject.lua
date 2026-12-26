local function getCurrentExperienceProject()
	local gameId = game.GameId
	local placeId = game.PlaceId

	return {
		universeId = if gameId ~= 0 then gameId else nil,
		placeId = if placeId ~= 0 then placeId else nil,
	}
end

return getCurrentExperienceProject