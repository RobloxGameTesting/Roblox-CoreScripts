local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)
local ArgCheck = require(parent.ArgCheck)

return function(p, p2)
	ArgCheck.isType(p, "table", "formatMessages.messages")
	ArgCheck.isType(p2, "table", "formatMessages.messageData")

	return Cryo.List.map(p, function(p)
		if p.placeId or p.shareLink then
			return Cryo.Dictionary.join(p2, p, {
				messageType = EnumMessageTypes.Link,
				content = Cryo.None,
			})
		end

		return Cryo.Dictionary.join(p2, p)
	end)
end