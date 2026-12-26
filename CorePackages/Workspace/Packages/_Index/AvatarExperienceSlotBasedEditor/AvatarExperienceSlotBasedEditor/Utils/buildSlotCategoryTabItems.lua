local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local Types = require(script.Parent.Parent.Types)
local Categories = require(script.Parent.Parent.Enums.Categories)

local function buildSlotCategoryTabItems(items, texts)
	local slotCategoryTabItems = {}
	for id, item in items do
		if not item.hide then
			table.insert(slotCategoryTabItems, {
				id = id,
				text = texts[item.nameTranslationKey] or item.nameTranslationKey,
			})
		end
	end
	table.sort(slotCategoryTabItems, function(a, b): boolean
		local index = items[a.id].index
		local index2 = items[b.id].index
		return index < index2
	end)
	return slotCategoryTabItems
end

return buildSlotCategoryTabItems