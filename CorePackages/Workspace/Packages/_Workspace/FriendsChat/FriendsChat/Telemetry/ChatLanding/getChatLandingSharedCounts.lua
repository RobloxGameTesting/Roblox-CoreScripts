local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local ConversationChannels = require(parent.AppChat.ConversationChannels)
local GetConversationListStore = require(parent.AppChat.GetConversationListStore)
local isUserPending = require(parent.AppChat.isUserPending)

local function getChatLandingSharedCounts(options)
	local options2 = options or {}
	local pendingConversationCount = 0
	local unfilteredConversationCount = 0

	for _, option in options2 do
		if isUserPending(option) then
			pendingConversationCount += 1
		end
		if option.moderationType == ConversationChannels.ModerationType.TrustedComms then
			unfilteredConversationCount += 1
		end
	end

	return {
		chatLandingListCount = #options2,
		pendingConversationCount = pendingConversationCount,
		unfilteredConversationCount = unfilteredConversationCount,
	}
end

return getChatLandingSharedCounts