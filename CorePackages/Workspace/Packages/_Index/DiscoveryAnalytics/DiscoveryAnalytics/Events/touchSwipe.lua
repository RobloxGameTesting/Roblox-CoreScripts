local parent = script:FindFirstAncestor("DiscoveryAnalytics").Parent
local ArgCheck = require(parent.ArgCheck)

local dirs = {
	[Enum.SwipeDirection.Up] = "up",
	[Enum.SwipeDirection.Right] = "right",
	[Enum.SwipeDirection.Down] = "down",
	[Enum.SwipeDirection.Left] = "left",
}

return function(object, p, elt, key, cstm)
	ArgCheck.isType(p, "string", "eventContext")
	ArgCheck.isType(elt, "string", "elementName")

	local state = {
		elt = elt,
		dir = dirs[key],
	}

	if cstm ~= nil then
		ArgCheck.isType(cstm, "string", "extraData")
		state.cstm = cstm
	end

	object:setRBXEventStream(p, "touchSwipe", state)
end