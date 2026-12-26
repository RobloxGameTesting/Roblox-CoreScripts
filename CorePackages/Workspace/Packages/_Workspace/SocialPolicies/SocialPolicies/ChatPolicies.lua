local function ChatPolicies(options)
	return {
		getChatConversationHeaderGroupDetails = function()
			return options.ChatConversationHeaderGroupDetails or false
		end,
		getChatHeaderSearch = function()
			return options.ChatHeaderSearch or false
		end,
		getChatHeaderCreateChatGroup = function()
			return options.ChatHeaderCreateChatGroup or false
		end,
		getChatHeaderHomeButton = function()
			return options.ChatHeaderHomeButton or false
		end,
		getChatHeaderNotifications = function()
			return options.ChatHeaderNotifications or false
		end,
		getChatPlayTogether = function()
			return options.ChatPlayTogether or false
		end,
		getChatShareGameToChatFromChat = function()
			return options.ChatShareGameToChatFromChat or false
		end,
		getChatTapConversationThumbnail = function()
			return options.ChatTapConversationThumbnail or false
		end,
		getChatReportingDisabled = function()
			return options.ChatReportingDisabled or false
		end,
		getChatViewProfileOption = function()
			return options.ChatViewProfileOption or false
		end,
		getContactImporterEnabled = function()
			return options.ContactImporterEnabled or false
		end,
	}
end

return ChatPolicies