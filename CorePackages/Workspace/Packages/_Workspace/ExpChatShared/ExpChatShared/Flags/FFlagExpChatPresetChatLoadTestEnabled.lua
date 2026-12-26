local UserInputService = game:GetService("UserInputService")

local FFlagExpChatPresetChatVREnabled = require(script.Parent.FFlagExpChatPresetChatVREnabled)

local function isSupportedPlatform() -- 1 equivalent call inferred from this helper
	if UserInputService.VREnabled then
		return FFlagExpChatPresetChatVREnabled
	end
	return true
end

return game:DefineFastFlag("ExpChatPresetChatLoadTestEnabled", false)
	and game:GetEngineFeature("TextChatPresetsEnabled")
	and isSupportedPlatform() -- inferred equivalent call