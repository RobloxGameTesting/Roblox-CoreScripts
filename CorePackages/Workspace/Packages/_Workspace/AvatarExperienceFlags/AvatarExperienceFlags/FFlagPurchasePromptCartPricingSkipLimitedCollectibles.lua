local AvatarExperienceFlags = script:FindFirstAncestor("AvatarExperienceFlags")
local parent = AvatarExperienceFlags.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagMarketplaceOffersOptOutRoot = SharedFlags.FFlagMarketplaceOffersOptOutRoot

return game:DefineFastFlag("PurchasePromptCartPricingSkipLimitedCollectibles2", false)
	and FFlagMarketplaceOffersOptOutRoot