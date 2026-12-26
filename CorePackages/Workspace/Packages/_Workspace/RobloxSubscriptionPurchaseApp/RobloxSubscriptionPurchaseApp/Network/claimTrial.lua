local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Promise = require(parent.Promise)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local Constants = require(RobloxSubscriptionPurchaseApp.Constants)
local HttpRequest = require(script.Parent.HttpRequest)
local SubscriptionGrantType = require(RobloxSubscriptionPurchaseApp.Enums.SubscriptionGrantType)

local ROBLOX_SUBSCRIPTION_PRODUCT_TYPE = Constants.ROBLOX_SUBSCRIPTION_PRODUCT_TYPE

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "subscriptions/v2/products",
	query = {
		{ name = "productType", value = ROBLOX_SUBSCRIPTION_PRODUCT_TYPE, optional = false },
		{ name = "includePurchased", value = "false", optional = false },
		{ name = "grantType", value = "{grantType}", optional = false },
	},
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "subscriptions/v2/products/" .. ROBLOX_SUBSCRIPTION_PRODUCT_TYPE .. "/{productId}/claim",
	query = {
		{
			name = "grantType",
			value = "{grantType}",
			optional = false,
		},
	},
})

return function(grantType)
	local httpRequest = HttpRequest.new()

	local result = urlBuilder({ grantType = grantType })

	return httpRequest:get(result):andThen(function(p)
		local product = p and p.products and p.products[1]
		local id = product and product.productKey and product.productKey.id
		if not id or id == "" then
			return Promise.reject("No eligible trial product found")
		end

		local result = urlBuilder2({ productId = id, grantType = grantType })

		return httpRequest:post(result, {})
	end)
end