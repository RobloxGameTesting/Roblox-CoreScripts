local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("AppChatPerfExperimentLayer", "Party.Chat.Perf")

local function getIsUserInTreatment(key: string) -- 4 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[key] ~= nil then
		return layerVariables[key]
	end

	return false
end

local function getChatLandingPaginationEnabled()
	return getIsUserInTreatment("IsChatLandingPaginationEnabled") -- inferred equivalent call
end

local function getChatConversationPaginationEnabled()
	return getIsUserInTreatment("IsChatConversationPaginationEnabled") -- inferred equivalent call
end

local function getChatMembersPaginationEnabled()
	return getIsUserInTreatment("IsChatMembersPaginationEnabled") -- inferred equivalent call
end

local function getChatConversationRenderingFixEnabled()
	return getIsUserInTreatment("IsChatConversationRenderingFixEnabled") -- inferred equivalent call
end

local function logExposure()
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
	if layerVariables ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getChatLandingPaginationEnabled = getChatLandingPaginationEnabled,
	getChatConversationPaginationEnabled = getChatConversationPaginationEnabled,
	getChatMembersPaginationEnabled = getChatMembersPaginationEnabled,
	getChatConversationRenderingFixEnabled = getChatConversationRenderingFixEnabled,
	logExposure = logExposure,
}