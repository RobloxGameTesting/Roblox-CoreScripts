local Players = game:GetService("Players")

return function(object, friendId, position, absolutePosition, rootPlaceId, fromWhere)
	assert(type(friendId) == "string", "Expected friendId to be a string")
	assert(type(position) == "number", "Expected position to be a number")
	assert(type(rootPlaceId) == "number", "Expected number to be a string")
	assert(type(fromWhere) == "string", "Expected fromWhere to be a string")
	assert(type(absolutePosition) == "number", "Expected absolutePosition to be a number")

	local userId = tostring(Players.LocalPlayer.UserId)

	object:setRBXEventStream("contactFriendFinder", "goToGameDetailInPeopleList", {
		uid = userId,
		friendId = friendId,
		position = position,
		absolutePosition = absolutePosition,
		rootPlaceId = rootPlaceId,
		fromWhere = fromWhere,
	})
end