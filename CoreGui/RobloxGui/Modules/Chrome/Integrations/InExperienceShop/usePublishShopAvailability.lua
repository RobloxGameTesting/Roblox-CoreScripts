local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local InExperienceOffers = require(CorePackages.Workspace.Packages.InExperienceOffers)
local useMappedSignal = require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal

local Service = require(Chrome.Service)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)

local getOffersStore = InExperienceOffers.getOffersStore

local function usePublishShopAvailability()
	local entry = Service:integrations()[Constants.IN_EXPERIENCE_SHOP_ID]
	local mappedSignal = useMappedSignal(if entry then entry.availability else nil)

	local isAvailable = mappedSignal == Service.AvailabilitySignal.Available

	React.useEffect(function()
		getOffersStore(false).setIsShopAvailable(isAvailable)
	end, { isAvailable })
end

return usePublishShopAvailability