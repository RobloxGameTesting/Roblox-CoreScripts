local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)

local function getMarketPlaceProductTypeFromItemType(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "AvatarBundle" then
		return Enum.MarketplaceProductType.AvatarBundle
	end
	return Enum.MarketplaceProductType.AvatarAsset
end

local function selectResultItems(p)
	local resultItems = {}
	if p.itemData then
		for _, v in p.itemData do
			table.insert(resultItems, {
				id = v.id,
				type = getMarketPlaceProductTypeFromItemType(v.type), -- inferred equivalent call

				status = if p.itemStatuses
					then p.itemStatuses[v.id] or Enum.MarketplaceItemPurchaseStatus.SystemError
					else Enum.MarketplaceItemPurchaseStatus.SystemError,
			})
		end
	end
	return resultItems
end

return selectResultItems