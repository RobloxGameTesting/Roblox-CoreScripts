local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Url = require(parent.Http).Url
local HttpRequest = require(script.Parent.HttpRequest)

local text = Url.APIS_URL .. "subscriptions/v2/referral-eligibility?"

return function(referrerId: number)
	local text2 = text .. Url:makeQueryString({ referrerId = tostring(referrerId) })
	local httpRequest = HttpRequest.new()
	return httpRequest:get(text2):andThen(function(p)
		if p and p.eligibility == "Eligible" then
			return { eligible = true, reason = nil }
		end
		return { eligible = false, reason = if p then p.ineligibilityReason else nil }
	end, function()
		return { eligible = false, reason = nil }
	end)
end