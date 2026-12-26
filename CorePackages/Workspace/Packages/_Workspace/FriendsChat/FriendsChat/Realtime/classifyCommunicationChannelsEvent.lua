local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local CommunicationChannelsTypes = require(parent.AppChat.CommunicationChannelsTypes)

local v = {
	kind = "ignore",
	channelId = nil,
}
local kinds = {
	MessageCreated = "fetchMessage",
	SystemMessageCreated = "fetchMessage",
	ChannelDeleted = "removeConversation",
	RemovedFromChannel = "removeConversation",
	ChannelArchived = "removeConversation",
	ChannelUpdated = "fetchConversationDetails",
	ParticipantsAdded = "fetchConversationDetails",
	ParticipantsRemoved = "fetchConversationDetails",
	ChannelMetadataUpdated = "fetchConversationDetails",
	AddedToChannel = "fetchConversationDetails",
	ChannelCreated = "fetchConversationDetails",
	ChannelUnarchived = "fetchConversationDetails",
	ChannelMarkedRead = "fetchConversationDetails",
}

local function classifyCommunicationChannelsEvent(data)
	if data == nil then
		return v
	end

	if data.ChannelVertical ~= "PlatformChat" then
		return v
	end

	if table.find(CommunicationChannelsTypes.ChannelTypeAllowlist, data.ChannelType) == nil then
		return v
	end

	local kind = kinds[data.Type]
	if kind == nil then
		return v
	end

	local channelId = data.ChannelId
	if channelId == nil or channelId == "" then
		return v
	end

	return {
		kind = kind,
		channelId = channelId,
	}
end

return classifyCommunicationChannelsEvent