local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

return require(parent.SharedFlags).FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell