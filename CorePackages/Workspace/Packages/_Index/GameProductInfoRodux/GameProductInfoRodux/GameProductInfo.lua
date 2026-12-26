local GameProductInfoRodux = script:FindFirstAncestor("GameProductInfoRodux")
local parent = GameProductInfoRodux.Parent
local Result = require(parent.Result)

local GameProductInfo = {}

function GameProductInfo.new()
	return {}
end

function GameProductInfo.mock(universeId)
	local gameProductInfo = GameProductInfo.new()
	gameProductInfo.universeId = universeId
	gameProductInfo.isForSale = true
	gameProductInfo.productId = 12345
	gameProductInfo.price = 5
	gameProductInfo.sellerId = 6789
	return gameProductInfo
end

function GameProductInfo.fromJsonData(data)
	local isNumber = type(data.universeId) == "number"
		and type(data.isForSale) == "boolean"
		and type(data.productId) == "number"
		and type(data.price) == "number"
		and type(data.sellerId) == "number"

	local isBoolean = data.fiatPurchaseData ~= nil
		and type(data.universeId) == "number"
		and type(data.isForSale) == "boolean"

	if not isNumber and not isBoolean then
		return Result.error("invalid data type")
	end

	local gameProductInfo = GameProductInfo.new()
	gameProductInfo.universeId = tostring(data.universeId)
	gameProductInfo.isForSale = data.isForSale
	gameProductInfo.productId = data.productId
	gameProductInfo.price = data.price
	gameProductInfo.sellerId = data.sellerId

	if data.fiatPurchaseData then
		gameProductInfo.localizedFiatPrice = data.fiatPurchaseData.localizedFiatPrice
		gameProductInfo.fiatBasePriceId = data.fiatPurchaseData.basePriceId
	end

	return Result.success(gameProductInfo)
end

return GameProductInfo