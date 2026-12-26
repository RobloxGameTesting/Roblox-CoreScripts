local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")

local getOffersForKey = require(InExperienceOffers.Utils.getOffersForKey)
local selectActiveOffer = require(InExperienceOffers.Utils.selectActiveOffer)

local Types = require(InExperienceOffers.Types)

local function getOfferBadgeText(p, p2: string?)
	if p2 == nil then
		return nil
	end

	local offers = getOffersForKey(p, p2)
	local activeOffer = selectActiveOffer(offers, "menuBadge")
	if activeOffer == nil then
		return nil
	end

	local menuBadge = activeOffer.presentationData.menuBadge
	return if menuBadge ~= nil then menuBadge.title else nil
end

return getOfferBadgeText