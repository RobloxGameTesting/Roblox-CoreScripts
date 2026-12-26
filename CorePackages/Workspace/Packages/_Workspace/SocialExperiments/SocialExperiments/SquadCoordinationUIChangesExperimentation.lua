local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("SquadCoordinationUiExperimentLayer", "Party.Coordination.UI")

local defineFastString2 = game:DefineFastString("SquadEnablePartyCoordinationUiVariant", "enablePartyCoordinationUi")
local partyCoordinationUiChangesEnabled = game:DefineFastFlag("ForceEnablePartyCoordinationUiChanges3", false)

local function getIsUserInTreatment(defineFastString3: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getPartyCoordinationUiChangesEnabled()
	return partyCoordinationUiChangesEnabled or getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
	if layerVariables ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getPartyCoordinationUiChangesEnabled = getPartyCoordinationUiChangesEnabled,
	logExposure = logExposure,
}