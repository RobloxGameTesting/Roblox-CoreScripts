local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local CampaignLocalizations = require(RobloxSubscriptionPurchaseApp.Store.CampaignLocalizations)

local FFlagSubscriptionSheetCampaignLocalizations = require(parent.SharedFlags).FFlagSubscriptionSheetCampaignLocalizations

local dict = {
	["Feature.RobloxSubscription.Heading.TTGrant"] = "Lorem ipsum dolor sit amet",
	["Feature.RobloxSubscription.Description.TTGrant"] = "Consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore.",
	["Feature.RobloxSubscription.Action.TTClaim"] = "Lorem ipsum",
	["Feature.RobloxSubscription.Label.TTBenefitCustomize"] = "Lorem ipsum dolor",
	["Feature.RobloxSubscription.Label.TTBenefitDiscount"] = "Sit amet consectetur",
	["Feature.RobloxSubscription.Label.TTBenefitPrivateServer"] = "Adipiscing elit sed",
	["Feature.RobloxSubscription.Label.TTBenefitRobux"] = "Eiusmod tempor incididunt",
}

local v = {}

local function usePlaceholderLocalization(items)
	local v2 = if FFlagSubscriptionSheetCampaignLocalizations
		then SignalsReact.useSignalState(CampaignLocalizations.getCampaignLocalizations)
		else v

	return React.useMemo(function()
		local result = {}
		for k, item in items do
			local entry = v2[item]
			if FFlagSubscriptionSheetCampaignLocalizations and entry then
				result[k] = entry
			else
				result[k] = dict[item] or item
			end
		end
		return result
	end, { items, v2 })
end

return usePlaceholderLocalization