local ContentProvider = game:GetService("ContentProvider")

local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet

local function getSubscriptionPurchaseUrl(p: string, p2: string?, p3: number?)
	local baseUrl = ContentProvider.BaseUrl

	local text
	if p2 then
		text = string.format(
			"%supgrades/paymentmethods?ctx=subscription&type=Blackbird&id=%s&paymentSessionId=%s",
			baseUrl,
			p,
			p2
		)
	else
		text = string.format("%supgrades/paymentmethods?ctx=subscription&type=Blackbird&id=%s", baseUrl, p)
	end

	if FFlagEnablePlusReferralLandingSheet and p3 then
		text ..= "&referrerId=" .. tostring(p3)
	end

	return text
end

return getSubscriptionPurchaseUrl