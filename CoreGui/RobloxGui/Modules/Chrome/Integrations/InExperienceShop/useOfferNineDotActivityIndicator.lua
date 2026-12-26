local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local SignalsReact = require(CorePackages.Packages.SignalsReact)

local InExperienceOffers = require(CorePackages.Workspace.Packages.InExperienceOffers)

local useNineDotActivityIndicator = require(Chrome.ChromeShared.Hooks.useNineDotActivityIndicator)

local getOffersStore = InExperienceOffers.getOffersStore
local NotificationLocation = InExperienceOffers.NotificationLocation

local function useOfferNineDotActivityIndicator()
	local signalState = SignalsReact.useSignalState(getOffersStore(false).getOfferNotificationShownWithEnum)

	useNineDotActivityIndicator("in_experience_offers", signalState == NotificationLocation.Hamburger)
end

return useOfferNineDotActivityIndicator