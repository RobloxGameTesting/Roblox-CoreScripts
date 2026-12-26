local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)

local function pinEquippedItems(p, itemIds)
	local result = table.create(#itemIds + #p)
	local itemIdSet = {}

	for _, itemId in itemIds do
		if not itemIdSet[itemId] then
			itemIdSet[itemId] = true
			table.insert(result, { itemType = "Asset", itemId = itemId })
		end
	end

	for _, value in p do
		if value.itemType ~= "Asset" or not itemIdSet[value.itemId] then
			table.insert(result, value)
		end
	end

	return result
end

return pinEquippedItems