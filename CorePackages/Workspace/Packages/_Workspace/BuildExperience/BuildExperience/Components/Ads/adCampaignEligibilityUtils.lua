local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)

local function getDefaultOffer(p)
	if p.feedback ~= nil and p.feedback.fundingType == "free" then
		return p.feedback
	elseif p.plays ~= nil and p.plays.fundingType == "free" then
		return p.plays
	end
	return p.feedback or p.plays
end

local function isUsableOffer(offer): boolean
	return typeof(offer) == "table"
		and (offer.campaignOption == "feedback" or offer.campaignOption == "plays")
		and (offer.fundingType == "free" or offer.fundingType == "paid")
		and typeof(offer.durationDays) == "number"
		and offer.durationDays % 1 == 0
		and offer.durationDays > 0
		and typeof(offer.priceRobux) == "number"
		and offer.priceRobux % 1 == 0
		and offer.priceRobux >= 0
		and (offer.fundingType == "free" or offer.priceRobux > 0)
end

local function getSelectableOffers(p)
	if p == nil or typeof(p.offers) ~= "table" then
		return nil
	end

	local feedback
	local plays
	for _, offer in p.offers do
		local isPaid = isUsableOffer(offer)
			and (offer.fundingType == "paid" or offer.fundingType == "free" and p.freeCreditsRemaining > 0)
		if isPaid and offer.campaignOption == "feedback" then
			feedback = offer
		elseif isPaid and offer.campaignOption == "plays" then
			plays = offer
		end
	end

	if feedback == nil and plays == nil then
		return nil
	end
	return {
		feedback = feedback,
		plays = plays,
	}
end

local function isEligibleForFreePromotion(data): boolean
	if data == nil or data.userEligible ~= true or data.universeEligible ~= true then
		return false
	end
	if FFlagEnablePaidAds then
		if typeof(data.offers) ~= "table" then
			return false
		end
		for _, offer in data.offers do
			if isUsableOffer(offer) and offer.fundingType == "free" then
				return true
			end
		end
		return false
	end
	return data.cardType == "promote_free"
end

local function freeCreditsRemaining(p) -- 1 equivalent call inferred from this helper
	return if p ~= nil then p.freeCreditsRemaining else 0
end

local function hasFreeCredit(data): boolean -- 1 equivalent call inferred from this helper
	return freeCreditsRemaining(data) > 0 -- inferred equivalent call
end

local function hasUsableOffer(data): boolean -- 1 equivalent call inferred from this helper
	if FFlagEnablePaidAds then
		return getSelectableOffers(data) ~= nil
	end
	local offer = if data ~= nil then data.offer else nil
	return offer ~= nil and offer.durationDays > 0
end

local function canCreateCampaign(data)
	if data == nil or data.userEligible ~= true or data.universeEligible ~= true then
		return false
	end
	if FFlagEnablePaidAds then
		return getSelectableOffers(data) ~= nil
	end
	return isEligibleForFreePromotion(data) and hasFreeCredit(data) and hasUsableOffer(data) -- inferred equivalent call
end

local function campaignSheetTerms(p, runStartMs: number)
	local offer = if p ~= nil then p.offer else nil
	return {
		runStartMs = runStartMs,
		durationDays = if offer ~= nil then offer.durationDays else nil,
		estimatedPriceRobux = if offer ~= nil then offer.displayAmountRobux else nil,
		campaignOffers = if FFlagEnablePaidAds then getSelectableOffers(p) else nil,
	}
end

return {
	getDefaultOffer = getDefaultOffer,
	isEligibleForFreePromotion = isEligibleForFreePromotion,
	freeCreditsRemaining = freeCreditsRemaining,
	hasFreeCredit = hasFreeCredit,
	hasUsableOffer = hasUsableOffer,
	getSelectableOffers = getSelectableOffers,
	canCreateCampaign = canCreateCampaign,
	campaignSheetTerms = campaignSheetTerms,
}