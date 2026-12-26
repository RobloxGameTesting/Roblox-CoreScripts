local VoiceDebugConsoleV2TestOverride = require(script.Parent.VoiceDebugConsoleV2TestOverride)
local Constants = require(script.Parent.Parent.Parent.Constants)

return function()
	local voiceDebugConsoleV2TestOverride = VoiceDebugConsoleV2TestOverride.get()
	if voiceDebugConsoleV2TestOverride ~= nil then
		return voiceDebugConsoleV2TestOverride
	end
	return game:GetEngineFeature(Constants.EngineFeature.VoiceChatDevConsoleTab2)
end