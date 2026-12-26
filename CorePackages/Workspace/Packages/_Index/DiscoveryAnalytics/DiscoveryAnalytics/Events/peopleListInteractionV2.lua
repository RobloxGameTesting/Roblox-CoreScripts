local Players = game:GetService("Players")

return function(object, btn, friendId, position, value, absolutePosition, p)
	assert(type(btn) == "string", "Expected buttonName to be a string")
	assert(type(friendId) == "string", "Expected friendId to be a string")
	assert(type(position) == "number", "Expected position to be a number")
	assert(value == nil or type(value) == "string", "Expected context to be nil or string")
	assert(type(absolutePosition) == "number", "Expected absolutePosition to be a number")
	assert(p == nil or type(p) == "table", "Expected extraArgs to be nil or table")

	local userId = tostring(Players.LocalPlayer.UserId)
	object:setRBXEventStream(value or "contactFriendFinder", "buttonClick", {
		uid = userId,
		friendId = friendId,
		position = position,
		btn = btn,
		absolutePosition = absolutePosition,
		universeId = if p then p.universeId else nil,
		source = if p then p.source else nil,
	})
end