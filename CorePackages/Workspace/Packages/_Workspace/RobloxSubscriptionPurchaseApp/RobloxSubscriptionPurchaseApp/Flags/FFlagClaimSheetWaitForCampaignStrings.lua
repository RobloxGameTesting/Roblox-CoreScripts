local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local FFlagTTOnboardingSheet = require(script.Parent.FFlagTTOnboardingSheet)
local FFlagAppIaHomeShowCampaignTab = require(parent.SharedFlags).FFlagAppIaHomeShowCampaignTab

return game:DefineFastFlag("ClaimSheetWaitForCampaignStrings", false)
	and FFlagTTOnboardingSheet
	and FFlagAppIaHomeShowCampaignTab