local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)

local Conversation = require(AppChat.SocialLibraries).Conversation
local getConversationTitle = require(AppChat.Conversations.getConversationTitle)
local getConversationGameId = Conversation.getConversationGameId

local populateUserIdsWithState = require(script.Parent.populateUserIdsWithState)
local getThumbnailsForUserIds = require(AppChat.Users.getThumbnailsForUserIds)
local getLastMessageContent = require(script.Parent.getLastMessageContent)

local getConversationTimestamp = require(AppChat.Utils.getConversationTimestamp)

return function(p, data)
	local participants = data.participants or {}
	local filtered = Cryo.List.filter(participants, function(participant)
		return participant ~= p.LocalUserId
	end)

	local usersByParticipant = {}
	local users = p.Users

	for _, participant in pairs(participants) do
		usersByParticipant[participant] = users[participant]
	end

	local v = {
		shortRelativeTime = data.lastUpdated and getConversationTimestamp(data.lastUpdated),
		longRelativeTime = data.lastUpdated and data.lastUpdated:GetLongRelativeTime(),
		unixTime = data.lastUpdated and data.lastUpdated:GetUnixTimestamp(),
	}

	return Cryo.Dictionary.join({
		id = data.id,
		title = getConversationTitle(data),
		participants = populateUserIdsWithState(p, participants),
		otherParticipants = filtered,
		isDefaultTitle = data.isDefaultTitle,

		hasGroupUp = data.hasGroupUp,

		lastMessageContent = getLastMessageContent(data) or "",
		hasUnreadMessages = data.hasUnreadMessages or false,

		thumbnails = getThumbnailsForUserIds(filtered),

		gameId = getConversationGameId(data, p.LocalUserId, usersByParticipant),

		serverState = data.serverState,

		moderationType = data.moderationType,
		userPendingStatus = data.userPendingStatus,
		conversationType = data.conversationType,
		osaAcknowledgementStatus = data.osaAcknowledgementStatus,
		userOptedIntoChatMessages = data.userOptedIntoChatMessages,
	}, v)
end