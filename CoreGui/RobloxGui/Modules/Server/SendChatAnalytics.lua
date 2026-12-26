local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

return function(p, state)
	if not state then
		state = {}
	end

	assert(state ~= nil, "eventTable must not be nil")

	state.gameId = tostring(game.GameId)
	state.placeId = tostring(game.PlaceId)

	RbxAnalyticsService:SendEventDeferred("rcc", "lua_chat_system", p, state)
end