local VoiceChatCore = script:FindFirstAncestor("VoiceChatCore")
local parent = VoiceChatCore.Parent

local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
game:DefineFastFlag("BatchVoiceParticipantsUpdates", false)
local defineFastString = game:DefineFastString("ThrottleVoiceParticipantsUpdateLayerName", "Voice.Performance")
local defineFastString2 = game:DefineFastString(
	"ThrottleVoiceParticipantsUpdateLayerValue",
	"BatchVoiceParticipantsUpdates"
)
local success
local result

if game:GetFastFlag("BatchVoiceParticipantsUpdates") then
	success, result = pcall(function()
		return IXPServiceWrapper:GetLayerData(defineFastString)
	end)
end

return function()
	return game:GetFastFlag("BatchVoiceParticipantsUpdates") and success and result and result[defineFastString2]
end