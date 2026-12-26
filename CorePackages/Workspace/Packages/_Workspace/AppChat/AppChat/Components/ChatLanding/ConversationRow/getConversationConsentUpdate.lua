local AppChat = script:FindFirstAncestor("AppChat")

local Constants = require(AppChat.Constants)
local ConversationChannels = require(AppChat.Models.ConversationChannels)

local dict = {
	[Constants.OptInVariant.OsaContextCard] = {
		field = "osaAcknowledgementStatus",
		value = ConversationChannels.OsaAcknowledgementStatus.Acknowledged,
	},
	[Constants.OptInVariant.ChatOptInInfoCard] = {
		field = "userOptedIntoChatMessages",
		value = ConversationChannels.UserOptedIntoChatMessagesStatus.OptedIn,
	},
}

return function(key: string?)
	if key == nil then
		return nil
	end
	return dict[key]
end