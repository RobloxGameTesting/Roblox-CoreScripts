local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local Constants = AvatarExperienceCommon.Constants

local function getEquippableAssetsFromTryOnItems(list)
	table.sort(list, function(a, b)
		return tonumber(a.itemRecency) < tonumber(b.itemRecency)
	end)

	local equippableAssets = {}

	for _, item in list do
		if item.itemId == Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
			continue
		end
		if item.itemType == Enum.AvatarItemType.Asset.Name then
			table.insert(equippableAssets, {
				assetId = item.itemId,
				assetTypeId = item.itemSubType,
				order = item.order,
			})
		elseif item.itemType == Enum.AvatarItemType.Bundle.Name then
			for assetId, v in item.bundleInfo do
				table.insert(equippableAssets, {
					assetId = assetId,
					assetTypeId = v.assetType,
					headShape = if v then v.headShape else nil,
				})
			end
		end
	end
	return equippableAssets
end

return getEquippableAssetsFromTryOnItems