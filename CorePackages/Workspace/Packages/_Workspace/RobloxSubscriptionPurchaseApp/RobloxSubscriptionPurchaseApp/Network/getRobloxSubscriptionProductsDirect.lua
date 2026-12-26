local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Url = require(parent.Http).Url
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local Constants = require(RobloxSubscriptionPurchaseApp.Constants)
local HttpRequest = require(script.Parent.HttpRequest)

local text = Url.APIS_URL .. "subscriptions/v2/products?"

return function(value: number?, flag: boolean?)
	local text2 = text .. Url:makeQueryString({
		productType = Constants.ROBLOX_SUBSCRIPTION_PRODUCT_TYPE,
		includePurchased = "false",
		referrerId = tostring(value or 0),
		includeUpgrades = if flag ~= nil then tostring(flag) else nil,
	})
	local httpRequest = HttpRequest.new()
	return httpRequest:get(text2):andThen(function(options)
		return (GetRobloxSubscriptionProductsModel.formatFromRest(options or {}))
	end)
end