local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local useHasAtLeastOneCatalogOffer = require(script.Parent.useHasAtLeastOneCatalogOffer)

local function useShouldFetchCartPricingForLookPurchasePrompt(): boolean
	local hasAtLeastOneCatalogOffer = useHasAtLeastOneCatalogOffer()

	if AvatarExperienceFlags.FFlagPurchasePromptCartPricingRequireOffer and not hasAtLeastOneCatalogOffer then
		return false
	end

	return true
end

return useShouldFetchCartPricingForLookPurchasePrompt