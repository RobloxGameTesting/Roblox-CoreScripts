local AppChat = script:FindFirstAncestor("AppChat")

local EnumScreens = require(AppChat.EnumScreens)
local getCurrentRoute = require(script.Parent.getCurrentRoute)

local function getIsInConversationForTelemetry(p): boolean
	local v = p
	while v and v._dangerouslyGetParent do
		local dangerouslyGetParent = v._dangerouslyGetParent()
		if not dangerouslyGetParent then
			break
		end
		v = dangerouslyGetParent
	end
	local currentRoute = if v then getCurrentRoute(v.state) else nil
	return currentRoute ~= nil and currentRoute.routeName == EnumScreens.ChatConversation
end

return getIsInConversationForTelemetry