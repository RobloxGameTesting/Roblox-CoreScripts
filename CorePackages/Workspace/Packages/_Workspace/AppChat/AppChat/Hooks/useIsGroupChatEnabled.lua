local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local getDeepValue = require(AppChat.Utils.getDeepValue)
local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)

local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)

return function()
	if FFlagAppChatUseSignalsForChatSettings then
		return useSignalState(GetFriendsChatSettingsStore(false).getGroupChatEnabled)
	end

	return useSelector(function(p)
		return getDeepValue(p, "ChatAppReducer.ChatSettings.groupChatEnabled") or false
	end)
end