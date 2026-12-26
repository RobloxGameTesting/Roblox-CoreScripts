local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint

local createPresetChatStore = require(ExpChat.Stores.GetPresetChatStore.createPresetChatStore)

local function hasPresetEmoji(items): boolean
	if not EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then
		return false
	end
	for _, item in items do
		for _, category in item.categories do
			for _, content in category.contents or {} do
				if content.kind == "Emoji" then
					return true
				end
			end
		end
	end
	return false
end

return hasPresetEmoji