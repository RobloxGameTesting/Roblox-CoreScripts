local Types = require(script.Parent.Parent.Types)
local Categories = require(script.Parent.Parent.Enums.Categories)

local function buildSlotCategoryLocalizationKeys(items)
	local nameTranslationKeys = {}
	for _, item in items do
		if not item.hide then
			nameTranslationKeys[item.nameTranslationKey] = item.nameTranslationKey
		end
	end
	return nameTranslationKeys
end

return buildSlotCategoryLocalizationKeys