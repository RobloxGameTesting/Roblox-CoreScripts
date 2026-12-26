local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useNavigation = require(parent.Navigation).useNavigation
local ItemRestrictions = AvatarExperienceCommon.Enums.ItemRestrictions
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local useHasAtLeastOneCatalogOffer = require(script.Parent.useHasAtLeastOneCatalogOffer)

local function isFree(p): boolean -- 1 equivalent call inferred from this helper
	local priceInRobux = p.priceInRobux
	return priceInRobux == nil or priceInRobux <= 0
end

local function isLimitedCollectible(p): boolean -- 1 equivalent call inferred from this helper
	local itemRestrictions = p.itemRestrictions
	if itemRestrictions == nil then
		return false
	end
	return itemRestrictions[ItemRestrictions.Limited] == true
		or itemRestrictions[ItemRestrictions.LimitedUnique] == true
		or itemRestrictions[ItemRestrictions.Collectible] == true
end

local function useShouldFetchCartPricingForPurchasePrompt(player): boolean
	local hasAtLeastOneCatalogOffer = useHasAtLeastOneCatalogOffer()
	local navigation = useNavigation()

	if player == nil then
		return false
	end

	if AvatarExperienceFlags.FFlagPurchasePromptCartPricingSkipFreeItems and isFree(player) then -- inferred equivalent call
		return false
	end

	if AvatarExperienceFlags.FFlagPurchasePromptCartPricingSkipLimitedCollectibles and isLimitedCollectible(player) then -- inferred equivalent call
		return false
	end

	if
		navigation
		and navigation.state
		and (
			navigation.state.routeName == AvatarScreen.TryOnItem
			or navigation.state.params and navigation.state.params.fromProfile
		)
	then
		return true
	end

	if AvatarExperienceFlags.FFlagPurchasePromptCartPricingRequireOffer and not hasAtLeastOneCatalogOffer then
		return false
	end

	return true
end

return useShouldFetchCartPricingForPurchasePrompt