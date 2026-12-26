local TextChatService = game:GetService("TextChatService")

return function(): boolean
	local isLegacyChatService = TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService
	return not isLegacyChatService
end