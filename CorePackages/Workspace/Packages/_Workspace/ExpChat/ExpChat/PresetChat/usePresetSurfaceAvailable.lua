local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local SignalsReact = require(parent.SignalsReact)

local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local FFlagExpChatUniverseChatPresetEnabled = require(ExpChat.Flags.FFlagExpChatUniverseChatPresetEnabled)
local Constants = require(ExpChat.PresetChat.Constants)

local function usePresetSurfaceAvailable(p): boolean
	local presetChatStore = GetPresetChatStore(false)
	local signalState = SignalsReact.useSignalState(presetChatStore.getIsEnabled)
	local signalState2 = SignalsReact.useSignalState(presetChatStore.getAccessLevel)

	if not signalState or signalState2 ~= Constants.AccessLevel.Enabled then
		return false
	end
	if p == nil and not FFlagExpChatUniverseChatPresetEnabled then
		return false
	end
	return true
end

return usePresetSurfaceAvailable