local IXPService = game:GetService("IXPService")

local CorePackages = game:GetService("CorePackages")
local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)

local GetFFlagVoiceChatDisruptiveVoiceNudgeForceUseNewDACopy = require(script.Parent.Parent.Flags.GetFFlagVoiceChatDisruptiveVoiceNudgeForceUseNewDACopy)

local defineFastString = game:DefineFastString("DisruptiveVoiceNudgeVariantIXPLayerName", "Voice.CivilityAndSafety")
local defineFastString2 = game:DefineFastString("DisruptiveVoiceNudgeVariantIXPVariableName", "UseNewDACopy")

local function VoiceNudgeUseNewDACopy()
	if GetFFlagVoiceChatDisruptiveVoiceNudgeForceUseNewDACopy() then
		return true
	end
	local success, result2 = pcall(function()
		return IXPService:GetUserLayerVariables(defineFastString)
	end)
	if not success or not result2 or result2[defineFastString2] == nil then
		result:debug(
			"Failed to get IXP data for layer: " .. defineFastString .. " with variable: " .. defineFastString2
		)
		return false
	end
	IXPService:LogUserLayerExposure(defineFastString)
	result:debug("Experiment variant for " .. defineFastString2 .. ": " .. tostring(result2[defineFastString2]))
	return result2[defineFastString2]
end

return VoiceNudgeUseNewDACopy