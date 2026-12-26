local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)

local function findItemById(items, id: string?, itemType)
	if id == nil or itemType == nil then
		return nil
	end
	for _, item in items do
		for _, item2 in item.items do
			if item2.id == id and item2.itemType == itemType then
				return item2
			end
		end
	end
	return nil
end

local function findBonusItemById(items, id: string?, itemType)
	if id == nil or itemType == nil then
		return nil
	end
	for _, item in items do
		local featuredRobuxPackage = item.featuredRobuxPackage
		if featuredRobuxPackage ~= nil then
			local bonusItemDetails = featuredRobuxPackage.bonusItemDetails
			if bonusItemDetails ~= nil and bonusItemDetails.id == id and bonusItemDetails.itemType == itemType then
				return bonusItemDetails
			end
		end
		local robuxPackages = item.robuxPackages
		if robuxPackages ~= nil then
			for _, robuxPackage in robuxPackages do
				local bonusItemDetails = robuxPackage.bonusItemDetails
				if bonusItemDetails ~= nil and bonusItemDetails.id == id and bonusItemDetails.itemType == itemType then
					return bonusItemDetails
				end
			end
		end
	end
	return nil
end

local function resolveItemForSelection(items, id: string?, itemType)
	local item = findItemById(items, id, itemType)
	if item ~= nil then
		return item
	end
	return findBonusItemById(items, id, itemType)
end

local function isRobuxBonusOnlySelection(items, id: string?, itemType): boolean
	if id == nil or itemType == nil then
		return false
	end
	if findItemById(items, id, itemType) ~= nil then
		return false
	end
	return findBonusItemById(items, id, itemType) ~= nil
end

return {
	findItemById = findItemById,
	findBonusItemById = findBonusItemById,
	resolveItemForSelection = resolveItemForSelection,
	isRobuxBonusOnlySelection = isRobuxBonusOnlySelection,
}