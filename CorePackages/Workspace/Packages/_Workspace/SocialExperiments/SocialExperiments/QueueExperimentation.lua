local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("FStringQueueExpLayer", "Party.Coordination.ExperienceJoin")

local defineFastString2 = game:DefineFastString("QueueEnableAutoJoinNewServerVariant", "enableAutoJoinNewServer")

local defineFastString3 = game:DefineFastString("QueueEnableJoinNewServerVariant", "enableJoinNewServerButton")
local isAutoJoinNewServerEnabled = game:DefineFastFlag("ForceEnableQueueAutoJoinNewServer2", false)
local isJoinNewServerButtonEnabled = game:DefineFastFlag("ForceEnableQueueJoinNewServerButton2", false)
local defineFastFlag = game:DefineFastFlag("EnableQueueExperimentation2", false)

local placeJoinStateEnabled = defineFastFlag and game:GetEngineFeature("PlaceJoinStateEnabled")

local function getIsUserInTreatment(defineFastString4: string) -- 2 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString4] ~= nil then
		return layerVariables[defineFastString4]
	end

	return false
end

local function getIsAutoJoinNewServerEnabled()
	return isAutoJoinNewServerEnabled or placeJoinStateEnabled and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function getIsJoinNewServerButtonEnabled()
	return isJoinNewServerButtonEnabled or placeJoinStateEnabled and getIsUserInTreatment(defineFastString3) -- inferred equivalent call
end

local function isInExperiment(): boolean
	if placeJoinStateEnabled then
		local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
		return layerVariables ~= nil
	end
	return false
end

local function logExposure()
	if placeJoinStateEnabled and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getIsJoinNewServerButtonEnabled = getIsJoinNewServerButtonEnabled,
	getIsAutoJoinNewServerEnabled = getIsAutoJoinNewServerEnabled,
	isInExperiment = isInExperiment,
	logExposure = logExposure,
}