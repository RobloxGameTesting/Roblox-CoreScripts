local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(conversationId, participants, title, lastUpdated)
	return {
		conversationId = conversationId,
		participants = participants,
		title = title,
		lastUpdated = lastUpdated,
	}
end)