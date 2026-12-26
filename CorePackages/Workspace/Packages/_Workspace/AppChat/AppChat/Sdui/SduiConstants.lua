local function getConversationTopModalConfigKey(p: string): string
	return `PartyChat-ConversationTopModal-{p}`
end

return {
	SurfaceKey = "PartyChat",
	ConversationTopModalIdentifier = "ConversationTopModal",
	getConversationTopModalConfigKey = getConversationTopModalConfigKey,
}