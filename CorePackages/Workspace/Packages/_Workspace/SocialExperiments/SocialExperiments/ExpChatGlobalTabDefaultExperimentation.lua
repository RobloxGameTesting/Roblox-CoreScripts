local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("ExpChatGlobalTabDefaultExperimentLayer", "ExperienceChat.TabOrder")

local defineFastString2 = game:DefineFastString("ExpChatGlobalTabDefaultVariant", "globalTabDefault")

local defineFastString3 = game:DefineFastString("ExpChatGlobalTabBubbleChatVariant", "globalTabBubbleChat")

local defineFastString4 = game:DefineFastString("ExpChatGlobalTabMessagePrefixVariant", "globalTabMessagePrefix")

local defineFastString5 = game:DefineFastString("ExpChatGlobalTabShortWelcomeVariant", "globalTabShortWelcomeMessage")

local isGlobalTabDefault = game:DefineFastFlag("ForceEnableExpChatGlobalTabDefault", false)
local isGlobalBubbleChatEnabled = game:DefineFastFlag("ForceEnableExpChatGlobalTabBubbleChat", false)

local isGlobalMessagePrefixEnabled = game:DefineFastFlag("ForceEnableExpChatGlobalTabMessagePrefix", false)

local defineFastFlag = game:DefineFastFlag("ForceEnableExpChatGlobalTabShortWelcome", false)

local function getIsUserInTreatment(defineFastString6: string) -- 4 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString6] ~= nil then
		return layerVariables[defineFastString6]
	end

	return false
end

local function getIsGlobalTabDefault()
	return isGlobalTabDefault or getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function getIsGlobalBubbleChatEnabled()
	return isGlobalBubbleChatEnabled or getIsUserInTreatment(defineFastString3) -- inferred equivalent call
end

local function getIsGlobalMessagePrefixEnabled()
	return isGlobalMessagePrefixEnabled or getIsUserInTreatment(defineFastString4) -- inferred equivalent call
end

local function getGlobalWelcomeMessageKey()
	return (defineFastFlag or getIsUserInTreatment(defineFastString5)) -- inferred equivalent call
		and "CoreScripts.TextChat.ChatWindow.ChatEnabled.Global3"
		or "CoreScripts.TextChat.ChatWindow.ChatEnabled.Global2"
end

local function logExposure()
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
	if layerVariables ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getIsGlobalTabDefault = getIsGlobalTabDefault,
	getIsGlobalBubbleChatEnabled = getIsGlobalBubbleChatEnabled,
	getIsGlobalMessagePrefixEnabled = getIsGlobalMessagePrefixEnabled,
	getGlobalWelcomeMessageKey = getGlobalWelcomeMessageKey,
	logExposure = logExposure,
}