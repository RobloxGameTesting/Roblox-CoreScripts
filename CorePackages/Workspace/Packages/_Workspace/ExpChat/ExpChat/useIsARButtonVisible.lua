local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local SignalsReact = require(parent.SignalsReact)

local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local getIsARButtonVisible = require(ExpChat.getIsARButtonVisible)

local function useIsARButtonVisible()
	local chatStatusStore = GetChatStatusStore(false)
	local signalState = SignalsReact.useSignalState(chatStatusStore.getChatStatus)

	local presetChatStore = GetPresetChatStore(false)
	local signalState2 = SignalsReact.useSignalState(presetChatStore.getIsEnabled)
	local signalState3 = SignalsReact.useSignalState(presetChatStore.getAccessLevel)

	return getIsARButtonVisible(signalState, signalState2, signalState3)
end

return useIsARButtonVisible