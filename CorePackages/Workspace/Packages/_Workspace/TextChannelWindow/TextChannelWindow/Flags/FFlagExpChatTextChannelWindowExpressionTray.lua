local UserInputService = game:GetService("UserInputService")

local FFlagDebugExpChatTextChannelWindowStaticExpressions = require(script.Parent.FFlagDebugExpChatTextChannelWindowStaticExpressions)
local defineFastFlag = game:DefineFastFlag("ExpChatPresetChatVREnabled", false)
local defineFastFlag2 = game:DefineFastFlag("ExpChatTextChannelWindowExpressionTray", false)

local function isSupportedPlatform() -- 1 equivalent call inferred from this helper
	if UserInputService.VREnabled then
		return defineFastFlag
	end
	return true
end

return defineFastFlag2
	and (game:GetEngineFeature("TextChatPresetsEnabled") or FFlagDebugExpChatTextChannelWindowStaticExpressions)
	and isSupportedPlatform() -- inferred equivalent call