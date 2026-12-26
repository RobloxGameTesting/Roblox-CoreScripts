local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local getTryOnItemReducerKey = AvatarExperienceCommon.Utils.getTryOnItemReducerKey

local function mapPurchaseItemsResponse(player)
	local lineItems = {}

	for _, fulfillmentGroup in player.fulfillmentGroups do
		for _, lineItem in fulfillmentGroup.lineItems do
			local id = if lineItem.assetId then lineItem.assetId else lineItem.bundleId
			local name
			if lineItem.assetId then
				name = Enum.AvatarItemType.Asset.Name
			else
				name = Enum.AvatarItemType.Bundle.Name
			end
			if id and name then
				lineItems[getTryOnItemReducerKey(id, name)] = {
					collectibleProductId = lineItem.collectibleProductId,
					agreedPriceRobux = lineItem.agreedPriceRobux,
					assetId = lineItem.assetId,
					bundleId = lineItem.bundleId,
					status = lineItem.status,
					errorReason = lineItem.errorReason,
				}
			end
		end
	end

	return {
		status = player.status,
		lineItems = lineItems,
	}
end

return mapPurchaseItemsResponse