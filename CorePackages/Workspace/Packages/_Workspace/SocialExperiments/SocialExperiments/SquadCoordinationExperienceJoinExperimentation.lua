local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString(
	"SquadCoordinationExperienceJoinExperimentLayer",
	"Party.Coordination.ExperienceJoin"
)

local defineFastFlag = game:DefineFastFlag("IsSquadCoordinationExperienceJoinExperimentExposureEnabled", false)
local isSquadLobbySessionEnabled = game:DefineFastFlag("IsSquadLobbySessionEnabled", false)

local function getIsUserInTreatment(key: string) -- 4 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[key] ~= nil then
		return layerVariables[key]
	end

	return false
end

local function getIsSquadLobbySessionEnabled()
	return isSquadLobbySessionEnabled
end

local function getShouldOpenSLPFromExpPickerEnabled()
	return getIsUserInTreatment("ShouldOpenSLPFromExpPickerEnabled") -- inferred equivalent call
end

local function getShouldShowFTUXOnExpPickerEnabled()
	return getIsUserInTreatment("ShouldShowFTUXOnExpPickerEnabled") -- inferred equivalent call
end

local function getIsSearchIconOnExpPickerEnabled()
	return getIsUserInTreatment("IsSearchIconOnExpPickerEnabled") -- inferred equivalent call
end

local function getIsNewTooltipCopyEnabled()
	return getIsUserInTreatment("IsNewTooltipCopyEnabled") -- inferred equivalent call
end

local function logExposure()
	if defineFastFlag and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getIsSquadLobbySessionEnabled = getIsSquadLobbySessionEnabled,
	getShouldOpenSLPFromExpPickerEnabled = getShouldOpenSLPFromExpPickerEnabled,
	getShouldShowFTUXOnExpPickerEnabled = getShouldShowFTUXOnExpPickerEnabled,
	getIsSearchIconOnExpPickerEnabled = getIsSearchIconOnExpPickerEnabled,
	getIsNewTooltipCopyEnabled = getIsNewTooltipCopyEnabled,
	logExposure = logExposure,
}