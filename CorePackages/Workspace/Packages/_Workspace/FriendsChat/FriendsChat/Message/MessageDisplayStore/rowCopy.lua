local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Foundation = require(parent.Foundation)
local getModeratedMaskText = require(parent.AppChat.getModeratedMaskText)
local getReplyLabelDescriptor = require(parent.AppChat.getReplyLabelDescriptor)

local NameInfo = require(script.Parent.NameInfo)
local classifyMessage = require(script.Parent.classifyMessage)
local useLocalize = require(script.Parent.Parent.Parent.Utils.useLocalize)

local IconName = Foundation.Enums.IconName
local FFlagEnableExperienceInviteCard = require(parent.SharedFlags).FFlagEnableExperienceInviteCard

local function systemIcon(kind: string)
	if FFlagEnableExperienceInviteCard and kind == "experienceInvite" then
		return IconName.Controller
	end
	return if kind == "party" then IconName.TwoPeopleSpeechBubble else IconName.CircleI
end

local function moderatedNoticeText(callback)
	return if callback then callback("Feature.Chat.Message.MessageContentModerated") else ""
end

local function hiddenNoticeText(displayName: string?, callback)
	if callback then
		return (callback({ "Feature.Chat.Message.CannotBeDisplayedThirdPerson", displayName = displayName }))
	end
	return ""
end

local function replyLabelText(data)
	local localUserId = data.localUserId
	local namesByUserId = data.namesByUserId
	local senderIsLocalUser = localUserId ~= nil and data.senderUserId == localUserId
	local senderRepliedToLocalUser = localUserId ~= nil and data.repliedToUserId == localUserId

	if
		NameInfo.isNameLoading(namesByUserId[data.senderUserId]) and not senderIsLocalUser
		or NameInfo.isNameLoading(namesByUserId[data.repliedToUserId]) and not senderRepliedToLocalUser
	then
		return nil
	end
	local name = namesByUserId[data.senderUserId]
	local name2 = namesByUserId[data.repliedToUserId]
	local replyLabelDescriptor = getReplyLabelDescriptor({
		senderIsLocalUser = senderIsLocalUser,
		senderRepliedToSelf = data.senderUserId == data.repliedToUserId,
		senderRepliedToLocalUser = senderRepliedToLocalUser,
		isGroup = data.isGroup,
		senderName = if name and name.name then name.name else "",
		repliedToName = if name2 and name2.name then name2.name else "",
	})
	return if data.localize then data.localize(replyLabelDescriptor) else ""
end

local function maskedBody(p)
	return getModeratedMaskText(p.messageId or p.body)
end

return {
	MODERATED_ICON = IconName.TriangleExclamation,
	HIDDEN_ICON = IconName.LockClosed,
	REPLY_ICON = IconName.ArrowCurlToLeft,
	systemIcon = systemIcon,
	moderatedNoticeText = moderatedNoticeText,
	hiddenNoticeText = hiddenNoticeText,
	maskedBody = maskedBody,
	replyLabelText = replyLabelText,
}