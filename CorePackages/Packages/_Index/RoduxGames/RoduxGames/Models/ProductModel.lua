local parent = script:FindFirstAncestor("RoduxGames").Parent
local t = require(parent.t)

local ProductModel = {}

function ProductModel.new(p)
	assert(ProductModel.isValid(p))

	ProductModel.__index = ProductModel

	setmetatable(p, ProductModel)

	return p
end

function ProductModel.mock(options)
	local options2 = options or {}

	local productModel = ProductModel.new({
		productId = options2.productId or "productId",
		sellerId = options2.sellerId or "sellerId",
		price = options2.price or 666,
		isForSale = options2.isForSale or true,
	})

	return productModel
end

function ProductModel.format(options)
	local productModel = ProductModel.new({
		productId = tostring(options.productId),
		sellerId = tostring(options.sellerId),
		isForSale = options.isForSale or false,
		price = options.price or 0,
	})

	return productModel
end

ProductModel.isValid = t.strictInterface({
	productId = t.string,
	sellerId = t.string,
	price = t.number,
	isForSale = t.boolean,
})

return ProductModel