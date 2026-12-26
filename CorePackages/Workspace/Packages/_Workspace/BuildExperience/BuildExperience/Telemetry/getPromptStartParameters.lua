local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FFlagBuildExperiencePromptIsInExperienceTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePromptIsInExperienceTelemetry)
local getAttachmentEventParameters = require(script.Parent.getAttachmentEventParameters)

local function getPromptStartParameters(player, admitted: boolean)
	local promptStartParameters = getAttachmentEventParameters.forPrompt(player)
	promptStartParameters.admitted = tostring(admitted)
	if FFlagBuildExperiencePromptIsInExperienceTelemetry then
		promptStartParameters.isInExperience = game.GameId == 0 and "false" or "true"
	end
	return promptStartParameters
end

return getPromptStartParameters