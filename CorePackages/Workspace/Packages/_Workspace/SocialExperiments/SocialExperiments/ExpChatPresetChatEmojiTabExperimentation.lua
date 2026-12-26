local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString(
	"ExpChatPresetChatEmojiTabExperimentLayer",
	"UniverseChat.PresetChat.Emojis"
)

local defineFastString2 = game:DefineFastString("ExpChatPresetChatEmojiTabEmojiIconVariable", "emojiIcon")

local defineFastString3 = game:DefineFastString(
	"ExpChatPresetChatEmojiTabEmphasizedRenderingVariable",
	"emphasizedRendering"
)

local isExperimentEnabled = game:DefineFastFlag("ExpChatPresetChatEmojiTabExperimentEnabled", false)

local done = false

local function getAssignment(defineFastString4: string) -- 3 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString4] ~= nil then
		return layerVariables[defineFastString4]
	end

	return nil
end

local function getIsTreatment(defineFastString: string): boolean -- 2 equivalent calls inferred from this helper
	if not isExperimentEnabled then
		return false
	end
	local assignment = getAssignment(defineFastString) -- inferred equivalent call
	return assignment == true or assignment == 1
end

local function getIsEmojiIconEnabled()
	return getIsTreatment(defineFastString2) -- inferred equivalent call
end

local function getIsEmphasizedRenderingEnabled()
	return getIsTreatment(defineFastString3) -- inferred equivalent call
end

local function logExposure()
	if not isExperimentEnabled or done then
		return
	end

	if getAssignment(defineFastString2) == nil and getAssignment(defineFastString3) == nil then -- inferred equivalent call
		return
	end

	done = true

	pcall(function()
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end)
end

return {
	getIsEmojiIconEnabled = getIsEmojiIconEnabled,
	getIsEmphasizedRenderingEnabled = getIsEmphasizedRenderingEnabled,
	logExposure = logExposure,
	isExperimentEnabled = isExperimentEnabled,
}