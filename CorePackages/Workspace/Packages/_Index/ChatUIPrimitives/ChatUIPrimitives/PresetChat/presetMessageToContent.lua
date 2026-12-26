local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint
local Types = require(script.Parent.Types)
local Types2 = require(script.Parent.Parent.UniversalMessage.Types)

local function presetMessageToContent(data) -- 1 equivalent call inferred from this helper
	if data.presetId == "" then
		return nil
	end

	return {
		kind = "preset",
		presetId = data.presetId,
		text = if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then data.text else data.value,
		presetVersion = data.presetVersion,
	}
end

local function presetMessageToExpressionItem(data)
	local content = presetMessageToContent(data) -- inferred equivalent call
	if content == nil then
		return nil
	end
	return { content = content }
end

return {
	presetMessageToContent = presetMessageToContent,
	presetMessageToExpressionItem = presetMessageToExpressionItem,
}