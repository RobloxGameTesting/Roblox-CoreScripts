local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local getThumbnailsForUserIds = require(AppChat.Users.getThumbnailsForUserIds)
local Conversation = require(AppChat.Models.Conversation)
local MessageModel = require(AppChat.Models.MessageModel)

local Cryo = require(parent.Cryo)

local result = require(AppChat.Logger):new(script.Name)

return function(p, data, messageId, data2, p2, isSending, p3)
	local isIncoming = data.senderTargetId ~= tostring(p.LocalUserId)
	local hasRepliesTo = data.repliesTo ~= nil

	local function timeDiffExceeds(p, p4, p5: number): boolean -- 2 equivalent calls inferred from this helper
		if not (p and p4 and p.sent and p4.sent) then
			return false
		end
		return math.abs(p.sent:GetUnixTimestamp() - p4.sent:GetUnixTimestamp()) > p5
	end
	local function isSystemMessage(p) -- 2 equivalent calls inferred from this helper
		return p and p.messageType == "System"
	end

	local function isModerated(p) -- 2 equivalent calls inferred from this helper
		return p and p.moderated == true
	end

	local function isHiddenMessage(p) -- 2 equivalent calls inferred from this helper
		return p and p.visibility == MessageModel.VisibilityTypes.Hidden
	end

	local function isReplyMessage(p) -- 2 equivalent calls inferred from this helper
		return p and p.repliesTo ~= nil
	end

	local function hasSenderChange(p, data) -- 2 equivalent calls inferred from this helper
		return p and data and p.senderTargetId ~= data.senderTargetId
	end

	local function hasModeratedBreak(a, b) -- 2 equivalent calls inferred from this helper
		return isModerated(a) or isModerated(b) -- inferred equivalent call
	end

	local showDateTime = if not p2 and data2.fetchedOldestMessage then true else timeDiffExceeds(data, p2, 300) -- inferred equivalent call

	local isNewSender = showDateTime
		or not p2
		or hasSenderChange(p2, data) -- inferred equivalent call
		or isSystemMessage(p2) -- inferred equivalent call
		or isReplyMessage(data) -- inferred equivalent call
		or isHiddenMessage(p2) -- inferred equivalent call
		or hasModeratedBreak(p2, data) -- inferred equivalent call
	local isLastMessageInMessageGroup = not p3
		or isSystemMessage(p3) -- inferred equivalent call
		or hasSenderChange(p3, data) -- inferred equivalent call
		or timeDiffExceeds(p3, data, 300) -- inferred equivalent call
		or isReplyMessage(p3) -- inferred equivalent call
		or isHiddenMessage(p3) -- inferred equivalent call
		or hasModeratedBreak(data, p3) -- inferred equivalent call
	local users = p.Users

	local senderTargetId = (isIncoming and isNewSender or hasRepliesTo) and data.senderTargetId
	local sender = {}

	if senderTargetId or isLastMessageInMessageGroup then
		local user = users[data.senderTargetId]

		sender = {
			id = if senderTargetId or isIncoming and isLastMessageInMessageGroup then data.senderTargetId else nil,

			thumbnail = if isIncoming and isLastMessageInMessageGroup
				then (if isIncoming and user then getThumbnailsForUserIds({ data.senderTargetId })[1] else nil)
				else nil,

			shouldShowName = if senderTargetId
				then data2.conversationType == Conversation.Type.MULTI_USER_CONVERSATION or hasRepliesTo
				else nil,
		}
	elseif data.senderType == MessageModel.SenderTypes.User and not data.senderTargetId then
		result:warning(`User message with no senderTargetId: {data.id}`)
	end

	local additionalProps = {
		placeId = data.placeId,
		universeId = data.gameLink and data.gameLink.universeId,
		senderUserId = isIncoming and data.senderTargetId or nil,
		isEarlyTesting = data.isEarlyTesting,
	}

	return Cryo.Dictionary.join(data, {
		conversationId = data2.id,
		messageId = messageId,
		position = p2 and p2.position + 1 or 1,
		isIncoming = isIncoming,
		isLastMessageInMessageGroup = isLastMessageInMessageGroup,
		isNewSender = isNewSender,
		sender = sender,
		isSending = isSending or false,
		showDateTime = showDateTime,
		additionalProps = additionalProps,
	})
end