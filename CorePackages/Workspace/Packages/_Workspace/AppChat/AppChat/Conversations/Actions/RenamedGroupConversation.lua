local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(conversationId, title, isDefaultTitle, lastUpdated)
	return {
		conversationId = conversationId,
		title = title,
		isDefaultTitle = isDefaultTitle,
		lastUpdated = lastUpdated,
	}
end)