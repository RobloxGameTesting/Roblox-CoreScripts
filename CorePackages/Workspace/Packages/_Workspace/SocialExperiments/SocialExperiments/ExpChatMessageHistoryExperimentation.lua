local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("ExpChatMessageHistoryLayer", "ExperienceChat.MessageHistory")

local defineFastString2 = game:DefineFastString("ExpChatHistoryMessageCountVariable", "historyMessageCount")

local defineFastString3 = game:DefineFastString("ExpChatHistoryMaxAgeSecondsVariable", "historyMaxAgeSeconds")

local defineFastFlag = game:DefineFastFlag("ForceEnableExpChatMessageHistory", false)
local maxCount = game:DefineFastInt("DebugExpChatHistoryMessageCount", 10)
local maxAgeSeconds = game:DefineFastInt("DebugExpChatHistoryMaxAgeSeconds", 0)

local layerVariables
local done = false

local function getHistoryArm(flag: boolean)
	if not flag then
		return nil
	end

	if layerVariables then
		return layerVariables
	end

	local defaultLayerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
	if defaultLayerVariables == nil or defaultLayerVariables[defineFastString2] == nil then
		if defineFastFlag then
			return {
				maxCount = maxCount,
				maxAgeSeconds = maxAgeSeconds,
			}
		end
		return nil
	end

	layerVariables = {
		maxCount = defaultLayerVariables[defineFastString2] or 0,
		maxAgeSeconds = defaultLayerVariables[defineFastString3] or 0,
	}
	return layerVariables
end

local function logExposure(flag: boolean)
	if done or not flag then
		return
	end

	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
	if layerVariables == nil or layerVariables[defineFastString2] == nil then
		return
	end

	done = true
	pcall(function()
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end)
end

return {
	getHistoryArm = getHistoryArm,
	logExposure = logExposure,
}