local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Promise = require(parent.Promise)

local ConversationChannels = require(AppChat.Models.ConversationChannels)

local EventNames = require(AppChat.Analytics.EventNames)
local CreateConversationError = require(AppChat.Analytics.Enums.CreateConversationError)

return function(p, p2, createdReason: string?)
	if not p then
		return Promise.reject("No conversation returned.")
	end
	if p.status == "failed" then
		return Promise.reject("Failed to create conversation.")
	end

	local conversationChannels = ConversationChannels.fromChannelsApi(p)

	if p2 then
		local createConversationResult
		if not conversationChannels then
			createConversationResult = CreateConversationError.InvalidResponse
		else
			createConversationResult = p.status
		end
		p2.fireAnalyticsEvent(EventNames.NewConversationCreated, {
			conversationId = conversationChannels.id,
			createConversationResult = createConversationResult,
			participantsCount = #conversationChannels.participants,
			createdReason = createdReason or "unknown",
		})
	end
	return conversationChannels
end