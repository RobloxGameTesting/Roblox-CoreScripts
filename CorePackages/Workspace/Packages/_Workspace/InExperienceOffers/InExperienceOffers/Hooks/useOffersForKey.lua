local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local parent = InExperienceOffers.Parent

local SignalsReact = require(parent.SignalsReact)

local GetOffersStore = require(InExperienceOffers.Stores.GetOffersStore)
local getOffersForKey = require(InExperienceOffers.Utils.getOffersForKey)

local Types = require(InExperienceOffers.Types)

local function useOffersForKey(p: string)
	local offersStore = GetOffersStore(false)
	local signalState = SignalsReact.useSignalState(offersStore.getOffers)
	return getOffersForKey(signalState, p)
end

return useOffersForKey