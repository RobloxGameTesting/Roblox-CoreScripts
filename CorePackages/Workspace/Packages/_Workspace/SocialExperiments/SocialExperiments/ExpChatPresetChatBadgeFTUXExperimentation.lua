local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local FFlagExpChatPresetChatBadgeExperimentCleanup = require(parent.SharedFlags).FFlagExpChatPresetChatBadgeExperimentCleanup

local defineFastString = game:DefineFastString("ExpChatPresetChatBadgeFTUXExperimentLayer", "UniverseChat.PresetChat")

local defineFastString2 = game:DefineFastString("ExpChatPresetChatBadgeFTUXVariable", "ChatIconBadged")

local isExperimentEnabled = game:DefineFastFlag("ExpChatEnablePresetChatBadgeFTUXExperimentation", false)

local defineFastInt = game:DefineFastInt("ExpChatPresetChatIconBadgeOverride", 0)

local done = false

local function getChatIconBadged() -- 2 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString2] ~= nil then
		return layerVariables[defineFastString2]
	end

	return nil
end

local function getShouldShowPresetChatIconBadge(): boolean
	if defineFastInt == 1 then
		return true
	elseif defineFastInt == 2 then
		return false
	end

	if not isExperimentEnabled then
		return not FFlagExpChatPresetChatBadgeExperimentCleanup
	end

	local chatIconBadged = getChatIconBadged() -- inferred equivalent call
	if chatIconBadged == nil then
		return not FFlagExpChatPresetChatBadgeExperimentCleanup
	end

	if FFlagExpChatPresetChatBadgeExperimentCleanup then
		return chatIconBadged == true or chatIconBadged == 1
	end

	return chatIconBadged == 1
end

local function logExposure()
	if not isExperimentEnabled or done then
		return
	elseif getChatIconBadged() == nil then -- inferred equivalent call
		return
	end

	done = true
	pcall(function()
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end)
end

return {
	getShouldShowPresetChatIconBadge = getShouldShowPresetChatIconBadge,
	logExposure = logExposure,
	isExperimentEnabled = isExperimentEnabled,
}