local GetCreatorStoreProductInfoUtil = {}

function GetCreatorStoreProductInfoUtil.fromProduct(player)
	local v = {}

	v.basePrice = player.basePrice
	v.purchasable = player.purchasable

	return v
end

return GetCreatorStoreProductInfoUtil