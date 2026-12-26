local parent = script.Parent
local parent2 = parent.Parent
local kind = require(parent.type)

local FFlagAppChatEnableReactions = require(parent2.SharedFlags).FFlagAppChatEnableReactions
local FFlagEnablePartyInvitePromptToast = require(parent2.SharedFlags).FFlagEnablePartyInvitePromptToast

local NotificationTypeEnum = kind.NotificationTypeEnum

local NotificationGroups = {
	ChatMessageGroup = {
		NotificationTypeEnum.ChatNewMessage,
		NotificationTypeEnum.SquadInvitation,
	},

	ChatLandingNotificationsGroup = {
		NotificationTypeEnum.ChatNewMessage,
		NotificationTypeEnum.SquadInvitation,
		NotificationTypeEnum.SquadStartPartyPrompt,
		NotificationTypeEnum.SquadNudgeInvite,
	},

	SquadNudgeInviteGroup = { NotificationTypeEnum.SquadNudgeInvite },

	SquadStartPartyPromptGroup = { NotificationTypeEnum.SquadStartPartyPrompt },

	SquadPartyInvitePromptGroup = { NotificationTypeEnum.SquadPartyInvitePrompt },
}

if FFlagAppChatEnableReactions then
	table.insert(NotificationGroups.ChatMessageGroup, NotificationTypeEnum.ChatMessageReaction)
	table.insert(NotificationGroups.ChatLandingNotificationsGroup, NotificationTypeEnum.ChatMessageReaction)
end

if FFlagEnablePartyInvitePromptToast then
	table.insert(NotificationGroups.ChatLandingNotificationsGroup, NotificationTypeEnum.SquadPartyInvitePrompt)
end

return NotificationGroups