local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)

local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)

return function()
	if FFlagAppChatUseSignalsForChatSettings then
		return useSignalState(GetFriendsChatSettingsStore(false).getRetrievalStatus)
	end

	return useSelector(function(p)
		return getDeepValue2(p, "ChatAppReducer.ChatSettings.retrievalStatus")
	end)
end