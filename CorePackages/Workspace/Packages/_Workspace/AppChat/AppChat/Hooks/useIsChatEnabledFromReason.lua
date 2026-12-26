local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local getDeepValue = require(AppChat.Utils.getDeepValue)
local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)

local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)

return function(kind: string)
	if FFlagAppChatUseSignalsForChatSettings then
		local friendsChatSettingsStore = GetFriendsChatSettingsStore(false)
		return useSignalState(
			if kind == "globalRulesEnabled" then friendsChatSettingsStore.getGlobalRulesEnabled elseif kind == "privacySettingsEnabled" then friendsChatSettingsStore.getPrivacySettingsEnabled else friendsChatSettingsStore.getThirdPartyPrivacySettingsEnabled
		)
	end

	return useSelector(function(p)
		return getDeepValue(p, `ChatAppReducer.ChatSettings.{kind}`) or false
	end)
end