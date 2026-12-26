local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local SharedFlags = require(parent.SharedFlags)
local Types = require(InExperienceShop.Types)
local findTopPicksSectionIndex = require(InExperienceShop.Utils.findTopPicksSectionIndex)
local FFlagPromoteRobuxInTopPicks = require(InExperienceShop.Flags.FFlagPromoteRobuxInTopPicks)
local FFlagHideBonusInShopWhenNotClaimable = require(InExperienceShop.Flags.FFlagHideBonusInShopWhenNotClaimable)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop
local FFlagEnableBonusJwtInShop = SharedFlags.FFlagEnableBonusJwtInShop
local BonusPromotionEligibility = require(InExperienceShop.Api.BonusPromotionEligibility)

local function findFirstBonusRobuxPackageWithPaymentSession(items)
	for _, item in items do
		local robuxPackages = item.robuxPackages
		if robuxPackages == nil then
			continue
		end
		for _, robuxPackage in robuxPackages do
			if robuxPackage.bonusItem ~= nil then
				return robuxPackage, item.paymentSessionId, item.bonusJwt
			end
		end
	end
	return nil, nil, nil
end

local function findFirstBonusRobuxPackage(items)
	local firstBonusRobuxPackage = findFirstBonusRobuxPackageWithPaymentSession(items)
	return firstBonusRobuxPackage
end

local function withoutFeaturedPromotion(items)
	local topPicksSectionIndex = findTopPicksSectionIndex(items)
	if topPicksSectionIndex == nil then
		return items
	end

	local item = items[topPicksSectionIndex]
	if item.featuredRobuxPackage == nil then
		return items
	end

	local clone = table.clone(items)
	clone[topPicksSectionIndex] = {
		id = item.id,
		name = item.name,
		items = item.items,
		categoryType = item.categoryType,
		stableCategoryId = item.stableCategoryId,
		categoryGroup = item.categoryGroup,
		robuxPackages = item.robuxPackages,
		featuredRobuxPackage = nil,
	}
	return clone
end

local function getBonusGamePassId(firstBonusRobuxPackage): string? -- 1 equivalent call inferred from this helper
	local bonusItem = firstBonusRobuxPackage.bonusItem
	if bonusItem == nil or bonusItem.type ~= "GamePass" then
		return nil
	end
	return tostring(bonusItem.id)
end

local function canPromoteBonusPackage(firstBonusRobuxPackage, dict): boolean -- 1 equivalent call inferred from this helper
	local bonusGamePassId = getBonusGamePassId(firstBonusRobuxPackage) -- inferred equivalent call
	if bonusGamePassId == nil then
		return false
	end

	if firstBonusRobuxPackage.bonusItemDetails == nil then
		return false
	end
	return dict[bonusGamePassId] == BonusPromotionEligibility.Eligible
end

local function promoteBonusRobuxPackageToTopPicks(items, p)
	if not FFlagEnableInExperienceShop or not FFlagPromoteRobuxInTopPicks then
		return withoutFeaturedPromotion(items)
	end

	local firstBonusRobuxPackage, paymentSessionId, bonusJwt = findFirstBonusRobuxPackageWithPaymentSession(items)
	if firstBonusRobuxPackage == nil then
		return withoutFeaturedPromotion(items)
	end
	local v = paymentSessionId ~= nil and paymentSessionId ~= ""
		or FFlagEnableBonusJwtInShop and bonusJwt ~= nil and bonusJwt ~= ""
	if FFlagHideBonusInShopWhenNotClaimable and not v then
		return withoutFeaturedPromotion(items)
	end

	local topPicksSectionIndex = findTopPicksSectionIndex(items)
	if topPicksSectionIndex == nil then
		return withoutFeaturedPromotion(items)
	elseif not canPromoteBonusPackage(firstBonusRobuxPackage, p) then -- inferred equivalent call
		return withoutFeaturedPromotion(items)
	end

	local item = items[topPicksSectionIndex]
	local featuredRobuxPackage = item.featuredRobuxPackage
	if featuredRobuxPackage ~= nil and featuredRobuxPackage.id == firstBonusRobuxPackage.id then
		local flag = item.paymentSessionId == paymentSessionId
		local flag2 = not FFlagEnableBonusJwtInShop or item.bonusJwt == bonusJwt
		if flag and flag2 then
			return items
		end
	end

	local clone = table.clone(items)
	local state = {
		id = item.id,
		name = item.name,
		items = item.items,
		categoryType = item.categoryType,
		stableCategoryId = item.stableCategoryId,
		categoryGroup = item.categoryGroup,
		paymentSessionId = item.paymentSessionId,
		bonusJwt = item.bonusJwt,
		robuxPackages = item.robuxPackages,
		featuredRobuxPackage = firstBonusRobuxPackage,
	}
	if paymentSessionId ~= nil then
		state.paymentSessionId = paymentSessionId
	end
	if FFlagEnableBonusJwtInShop and bonusJwt ~= nil then
		state.bonusJwt = bonusJwt
	end
	clone[topPicksSectionIndex] = state
	return clone
end

return {
	findFirstBonusRobuxPackage = findFirstBonusRobuxPackage,
	getBonusGamePassId = getBonusGamePassId,
	withoutFeaturedPromotion = withoutFeaturedPromotion,
	promoteBonusRobuxPackageToTopPicks = promoteBonusRobuxPackageToTopPicks,
}