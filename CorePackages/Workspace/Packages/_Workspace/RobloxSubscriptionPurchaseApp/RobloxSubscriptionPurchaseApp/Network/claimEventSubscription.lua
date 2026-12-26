local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local HttpRequest = require(script.Parent.HttpRequest)

local eventType = game:DefineFastString("AXGetEventEligibilityEventName", "TurkeyTrot")
local id = game:DefineFastString("AXGetEventEligibilityProductId", "3401490850583284716")
local kind = game:DefineFastString("AXGetEventEligibilityProductType", "RobloxPlus")

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "subscriptions/v2/events/claim",
})

return function()
	local httpRequest = HttpRequest.new()
	return httpRequest:post(urlBuilder(), {
		eventType = eventType,
		subscriptionProductKey = {
			id = id,
			type = kind,
		},
	})
end