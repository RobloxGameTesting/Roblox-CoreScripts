local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)

local function assetOrderRelativeEqual(actual, expected, dict): boolean
	local list = {}

	local equippedAssets = actual.equipped.EquippedAssets
	local equippedAssets2 = expected.equipped.EquippedAssets

	if equippedAssets == nil and equippedAssets2 == nil then
		return true
	elseif equippedAssets == nil or equippedAssets2 == nil then
		return false
	end

	for assetTypeId, equippedAsset in equippedAssets do
		if dict[assetTypeId] ~= nil then
			for itemId, v in equippedAsset do
				if v.order ~= nil then
					table.insert(list, {
						itemId = itemId,
						assetTypeId = assetTypeId,
						order = v.order,
					})
				end
			end
		end
	end

	for _, tryOnItem in actual.tryOn.OutfitTryOn.TryOnItems or {} do
		if dict[tryOnItem.itemSubType] ~= nil and tryOnItem.order ~= nil then
			table.insert(list, {
				itemId = tryOnItem.itemId,
				assetTypeId = tryOnItem.itemSubType,
				order = tryOnItem.order,
			})
		end
	end

	table.sort(list, function(a, b)
		return a.order < b.order
	end)

	local order
	for _, item in list do
		if order == nil then
			order = item.order
		end

		if equippedAssets2[item.assetTypeId] ~= nil and equippedAssets2[item.assetTypeId][item.itemId] ~= nil then
			if
				equippedAssets2[item.assetTypeId][item.itemId].order == nil
				or order > equippedAssets2[item.assetTypeId][item.itemId].order
			then
				return false
			end
			order = equippedAssets2[item.assetTypeId][item.itemId].order
		else
			local flag = false
			for _, tryOnItem in expected.tryOn.OutfitTryOn.TryOnItems or {} do
				if item.itemId == tryOnItem.itemId then
					if tryOnItem.order == nil or order > tryOnItem.order then
						return false
					end
					flag = true
					order = tryOnItem.order
					break
				end
			end

			if not flag then
				return false
			end
		end
	end

	return true
end

return assetOrderRelativeEqual