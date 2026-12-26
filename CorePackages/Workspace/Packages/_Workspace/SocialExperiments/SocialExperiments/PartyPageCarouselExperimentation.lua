local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("FStringPartyPageCarouselExpLayer", "Party.Coordination.UI")
local defineFastString2 = game:DefineFastString("PartyPageCarouselVariant", "enablePartyCoordinationUi")
local partyPageCarouselEnabled = game:DefineFastFlag("ForceEnableSocialCarouselPartyPage5", false)

local defineFastFlag = game:DefineFastFlag("EnablePartyPageCarouselExperimentation4", false)

local function getIsUserInTreatment(defineFastString3: string) -- 2 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getPartyPageCarouselEnabled()
	return partyPageCarouselEnabled or defineFastFlag and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function getAppChatFormFactorEnabled()
	return partyPageCarouselEnabled or defineFastFlag and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	if defineFastFlag and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getAppChatFormFactorEnabled = getAppChatFormFactorEnabled,
	getPartyPageCarouselEnabled = getPartyPageCarouselEnabled,
	logExposure = logExposure,
}