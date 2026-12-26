local CollectibleInstance = {}

function CollectibleInstance.new()
	return {}
end

function CollectibleInstance.fromGetCollectibleItemInstances(data)
	local v = {}

	v.collectibleInstanceId = data.collectibleInstanceId
	v.collectibleItemId = data.collectibleItemId
	v.collectibleProductId = data.collectibleProductId
	v.serialNumber = data.serialNumber
	v.instanceState = data.instanceState
	v.saleState = data.saleState
	v.price = data.price

	return v
end

return CollectibleInstance