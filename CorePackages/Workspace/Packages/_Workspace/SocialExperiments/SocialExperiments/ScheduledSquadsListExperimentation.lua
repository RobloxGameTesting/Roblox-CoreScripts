local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("ScheduledSquadsListExpLayer", "")

local defineFastString2 = game:DefineFastString(
	"ScheduledSquadsListChatLandingScreenEntrypointVariant",
	"enableTopBarEntrypoint"
)

local defineFastFlag = game:DefineFastFlag("EnableScheduledSquadsListExperimentation_dev", false)

local isTopBarEntrypointEnabled = game:DefineFastFlag("EnableScheduledSquadsTopBarEntrypoint_dev", false)

local function getIsUserInTreatment(defineFastString3: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getIsTopBarEntrypointEnabled()
	return isTopBarEntrypointEnabled or defineFastFlag and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	if defineFastFlag and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getIsTopBarEntrypointEnabled = getIsTopBarEntrypointEnabled,
	logExposure = logExposure,
}