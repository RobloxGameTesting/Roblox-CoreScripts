local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager
local SharedFlags = require(parent.SharedFlags)

local defineFastString = game:DefineFastString(
	"FStringLuckyRecommendationExpLayer",
	"Party.Coordination.ExperienceJoin3"
)

local defineFastString2 = game:DefineFastString("LuckyRecommendationEnableVariant", "enableLuckyRecommendation")

local FFlagForceEnableLuckyRecommendation = SharedFlags.FFlagForceEnableLuckyRecommendation
local FFlagEnableLuckyRecommendationExperimentation = SharedFlags.FFlagEnableLuckyRecommendationExperimentation

local function getIsUserInTreatment(defineFastString3: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getLuckyRecommendationEnabled()
	return FFlagForceEnableLuckyRecommendation
		or FFlagEnableLuckyRecommendationExperimentation and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	if
		not FFlagForceEnableLuckyRecommendation
		and FFlagEnableLuckyRecommendationExperimentation
		and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil
	then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getLuckyRecommendationEnabled = getLuckyRecommendationEnabled,
	logExposure = logExposure,
}