local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString(
	"ExpChatNewSystemMessagesExperimentLayer",
	"ExperienceChat.SystemMessages"
)

local defineFastString2 = game:DefineFastString("ExpChatNewSystemMessagesVariant", "enableNewSystemMessages")
local newSystemMessagesEnabled = game:DefineFastFlag("ForceEnableExpChatNewSystemMessages", false)

local isExperimentEnabled = game:DefineFastFlag("EnableExpChatNewSystemMessagesExperimentation", false)

local function getIsUserInTreatment(defineFastString3: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getNewSystemMessagesEnabled()
	return newSystemMessagesEnabled or isExperimentEnabled and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	if isExperimentEnabled and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getNewSystemMessagesEnabled = getNewSystemMessagesEnabled,
	logExposure = logExposure,
	isExperimentEnabled = isExperimentEnabled,
}