local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString(
	"ExpChatPresetChatAutocompleteExperimentLayer",
	"UniverseChat.PresetChatAutocomplete"
)

local defineFastString2 = game:DefineFastString("ExpChatPresetChatAutocompleteVariable", "AutocompleteEnabled")

local defineFastString3 = game:DefineFastString(
	"ExpChatPresetChatAutocompleteSearchModeVariable",
	"AutocompleteSearchMode"
)

local defineFastString4 = game:DefineFastString(
	"ExpChatPresetChatAutocompleteMinQueryLengthVariable",
	"AutocompleteMinQueryLength"
)

local defineFastInt = game:DefineFastInt("ExpChatPresetAutocompleteRegularIxpOverride", 0)

local defineFastInt2 = game:DefineFastInt("ExpChatPresetAutocompleteSearchModeOverride", -1)

local defineFastInt3 = game:DefineFastInt("ExpChatPresetAutocompleteMinQueryLengthOverride", 0)

local done = false

local function getAutocompleteAssignment() -- 2 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString2] ~= nil then
		return layerVariables[defineFastString2]
	end

	return nil
end

local function isEnabled(): boolean
	if defineFastInt == 1 then
		return true
	elseif defineFastInt == 2 then
		return false
	end
	local autocompleteAssignment = getAutocompleteAssignment() -- inferred equivalent call
	return autocompleteAssignment == true or autocompleteAssignment == 1
end

local function getSearchVariant()
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString) or {}

	local mode
	if defineFastInt2 >= 0 then
		mode = defineFastInt2
	else
		mode = tonumber(layerVariables[defineFastString3])
	end

	local minQueryLength
	if defineFastInt3 > 0 then
		minQueryLength = defineFastInt3
	else
		minQueryLength = tonumber(layerVariables[defineFastString4])
	end

	if minQueryLength ~= nil and minQueryLength < 1 then
		minQueryLength = nil
	end

	return {
		mode = mode,
		minQueryLength = minQueryLength,
	}
end

local function logExposure()
	if done or getAutocompleteAssignment() == nil then -- inferred equivalent call
		return
	end

	done = true

	pcall(function()
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end)
end

return {
	isEnabled = isEnabled,
	getSearchVariant = getSearchVariant,
	logExposure = logExposure,
}