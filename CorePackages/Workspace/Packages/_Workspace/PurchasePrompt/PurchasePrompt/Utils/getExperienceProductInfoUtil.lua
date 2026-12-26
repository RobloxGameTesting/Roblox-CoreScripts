local GetExperienceProductInfoUtil = {}

function GetExperienceProductInfoUtil.fromProduct(data)
	local v = {}

	v.universeId = data.universeId
	v.isForSale = data.isForSale
	v.productId = data.productId
	v.price = data.price
	v.sellerId = data.sellerId

	return v
end

return GetExperienceProductInfoUtil