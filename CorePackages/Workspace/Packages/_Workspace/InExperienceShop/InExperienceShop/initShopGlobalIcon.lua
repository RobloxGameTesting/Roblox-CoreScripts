local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)
local InExperienceOffers = require(parent.InExperienceOffers)
local FFlagEnableExperienceShopGlobalIcon = require(InExperienceShop.Flags.FFlagEnableExperienceShopGlobalIcon)
local FFlagOfferNotifyOnGlobalIcon = SharedFlags.FFlagOfferNotifyOnGlobalIcon
local FFlagEnableFreeTrialBlueDot = require(InExperienceShop.Flags.FFlagEnableFreeTrialBlueDot)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local GetShopGlobalIconStore = require(InExperienceShop.Stores.GetShopGlobalIconStore)

local function initShopGlobalIcon()
	if not FFlagEnableExperienceShopGlobalIcon then
		return nil
	end

	local shopGlobalIconStore = GetShopGlobalIconStore(false)

	local effect
	effect = Signals.createEffect(function(p)
		local result = getInExperienceShopStore(false)
		if result.getLoading(p) then
			return
		end
		if not result.getGlobalIconBackendEnabled(p) then
			return
		end
		shopGlobalIconStore.setEnabled(true)
		if FFlagOfferNotifyOnGlobalIcon then
			InExperienceOffers.getOffersStore(false).setInExperienceShopGlobalIconAvailable(true)
		end
		if not FFlagOfferNotifyOnGlobalIcon then
			shopGlobalIconStore.setStatusIndicatorEnabled(result.getGlobalIconHasNewOffers(p))
		end
		task.defer(function()
			if effect then
				effect()
				effect = nil
			end
		end)
	end)

	local effect2
	if FFlagOfferNotifyOnGlobalIcon then
		effect2 = Signals.createEffect(function(p)
			local offerNotificationShown = InExperienceOffers.getOffersStore(p).getOfferNotificationShownWithEnum(p)
			shopGlobalIconStore.setStatusIndicatorEnabled(
				offerNotificationShown == InExperienceOffers.NotificationLocation.GlobalIcon
			)
		end)
	end

	local effect3
	if FFlagEnableFreeTrialBlueDot then
		local submitFreeTrialBlueDot = require(InExperienceShop.submitFreeTrialBlueDot)
		effect3 = Signals.createEffect(function(p)
			local shopIconBlueDotShowing = submitFreeTrialBlueDot.isShopIconBlueDotShowing(p)
			shopGlobalIconStore.setFreeTrialStatusIndicatorEnabled(shopIconBlueDotShowing)
			if shopIconBlueDotShowing then
				submitFreeTrialBlueDot.reportMounted()
				submitFreeTrialBlueDot.reportViewed()
			end
		end)
	end

	return function()
		if effect then
			effect()
			effect = nil
		end
		if effect2 then
			effect2()
			effect2 = nil
		end
		if effect3 then
			effect3()
			effect3 = nil
			shopGlobalIconStore.setFreeTrialStatusIndicatorEnabled(false)
		end

		if FFlagOfferNotifyOnGlobalIcon then
			InExperienceOffers.getOffersStore(false).setInExperienceShopGlobalIconAvailable(false)
		end
	end
end

return initShopGlobalIcon