local Players = game:GetService("Players")

return function(object, playerId, placeId, rootPlaceId, gameInstanceId, joinAttemptJoinId, source)
	assert(type(playerId) == "string", "Expected playerId to be a string")
	assert(type(placeId) == "string", "Expected placeId to be a string")
	assert(type(rootPlaceId) == "number", "Expected rootPlaceId to be a number")

	if gameInstanceId then
		assert(type(gameInstanceId) == "string", "Expected gameInstanceId to be a string")
	end

	if joinAttemptJoinId then
		assert(type(joinAttemptJoinId) == "string", "Expected joinAttemptId to be a string")
	end

	if source then
		assert(type(source) == "string", "Expected source to be a string")
	end

	local userId = tostring(Players.LocalPlayer.UserId)

	object:setRBXEventStream("PlacesList", "joinGameInPlacesList", {
		uid = userId,
		playerId = playerId,
		placeId = placeId,
		rootPlaceId = rootPlaceId,
		gameInstanceId = gameInstanceId,
		joinAttemptJoinId = joinAttemptJoinId,
		source = source,
	})
end