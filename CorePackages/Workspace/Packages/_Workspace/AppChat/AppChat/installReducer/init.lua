local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Rodux = require(parent.Rodux)
local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)

return function()
	return Rodux.combineReducers({
		ChatSettings =
			if FFlagAppChatUseSignalsForChatSettings then nil else require(AppChat.installReducer.ChatSettings),
		Conversations = require(AppChat.installReducer.Conversations),
		ConversationsAsync = require(AppChat.installReducer.ConversationsAsync),
		Friends = require(script.Friends),

		Modals = if FFlagAppChatUseSignalsForModals then nil else require(script.Modals),
		ParticipantMetadata = require(script.ParticipantMetadata),
		networkStatus = require(AppChat.Http.RoduxNetworking).installReducer(),
	})
end