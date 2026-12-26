local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("SquadQuickStartExperimentLayer", "Party.Formation.Create.User")

local defineFastString2 = game:DefineFastString("SquadEnablePartyQuickStartVariant", "enablePartyQuickStartChanges")
local partyQuickStartChangesEnabled = game:DefineFastFlag("EnablePartyQuickStartChanges2", false)

local function getIsUserInTreatment(defineFastString3: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getPartyQuickStartChangesEnabled()
	return partyQuickStartChangesEnabled or getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getPartyQuickStartChangesEnabled = getPartyQuickStartChangesEnabled,
	logExposure = logExposure,
}