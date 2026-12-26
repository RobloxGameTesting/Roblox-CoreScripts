local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local function hasPreset(item): boolean
	for _, category in item.categories do
		for _, item2 in category.items do
			if item2.content.kind == "preset" then
				return true
			end
		end
	end
	return false
end

local function withPresetDisclaimer(items, callback)
	local result = {}
	for _, item in items do
		if item.footerText == nil and hasPreset(item) then
			item = table.clone(item)
			item.footerText = callback("Feature.Chat.PresetChat.Disclaimer")
		end
		table.insert(result, item)
	end
	return result
end

return withPresetDisclaimer