local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local parent = InExperienceOffers.Parent

local SignalsReact = require(parent.SignalsReact)

local GetOffersStore = require(InExperienceOffers.Stores.GetOffersStore)
local getOfferBadgeText = require(InExperienceOffers.Utils.getOfferBadgeText)

local function useOfferBadgeText(p: string?)
	local signalState = SignalsReact.useSignalState(GetOffersStore(false).getOffers)
	return getOfferBadgeText(signalState, p)
end

return useOfferBadgeText