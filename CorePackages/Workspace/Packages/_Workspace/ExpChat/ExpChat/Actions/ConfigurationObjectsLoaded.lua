local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(options)
	return {
		bubbleChatSettings = options.bubbleChatSettings or {},
		chatWindowSettings = options.chatWindowSettings or {},
		chatInputBarSettings = options.chatInputBarSettings or {},
		channelTabsSettings = options.channelTabsSettings or {},
	}
end)