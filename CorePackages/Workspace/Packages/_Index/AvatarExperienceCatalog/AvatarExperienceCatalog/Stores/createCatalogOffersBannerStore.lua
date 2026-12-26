local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Players = game:GetService("Players")

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogOffersBannerMockApi = AvatarExperienceFlags.FFlagAXCatalogOffersBannerMockApi
local PurchasePromptLite = require(parent.PurchasePromptLite)
local Signals = require(parent.Signals)
local LuauPolyfill = require(parent.LuauPolyfill)

local Constants = require(AvatarExperienceCatalog.Constants)
local getMarketplaceOffersBanner = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.getMarketplaceOffersBanner)
local getMarketplaceOffersBanner2 = getMarketplaceOffersBanner.getMarketplaceOffersBanner
local mockGetOffersForUser = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.mockGetOffersForUser).mockGetOffersForUser
local MarketplaceOffersBannerTypes = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.MarketplaceOffersBannerTypes)
local getLocalUserId = require(AvatarExperienceCatalog.Utils.getLocalUserId)

local function createCatalogOffersBannerStore()
	local signal, setPayload = Signals.createSignal(nil)
	local signal2, setDismissed = Signals.createSignal(false)
	local signal3, fn = Signals.createSignal(false)
	local signal4, fn2 = Signals.createSignal(false)

	local v

	local function notifyPurchaseCompleted() end

	local function fetchOffers(callback, p)
		v = callback
		fn(true)

		local done = false
		local done2 = false
		local fn3

		local function finishOnce(done: boolean) -- 6 equivalent calls inferred from this helper
			if done2 then
				return
			end
			done2 = true
			fn(false)
			if not done then
				fn2(true)
			end
		end

		local function cleanup()
			if done then
				return
			end
			done = true
			if fn3 then
				fn3()
			end
			finishOnce(true) -- inferred equivalent call
		end

		if FFlagAXCatalogOffersBannerMockApi then
			local mockGetOffersForUser2, v2 = mockGetOffersForUser()
			fn3 = v2

			mockGetOffersForUser2:andThen(function(p)
				if not done and p then
					sendAXCounterV2(Constants.COUNTERS.CatalogOffersBanner.fetchSucceeded)
					setPayload(p)
				end
				finishOnce(done) -- inferred equivalent call
			end)
				:catch(function(err)
					if not done then
						sendAXCounterV2(Constants.COUNTERS.CatalogOffersBanner.fetchFailed)
						warn("[catalogOffersBannerStore] mock failed:", err)
					end
					finishOnce(done) -- inferred equivalent call
				end)
			return cleanup
		end

		local localUserId = getLocalUserId(Players)
		if localUserId == nil then
			warn("[catalogOffersBannerStore] no LocalPlayer; skipping offers fetch")
			finishOnce(false) -- inferred equivalent call
			return function() end
		end

		local marketplaceOffersBanner, v2 = getMarketplaceOffersBanner2(localUserId, callback, p)
		fn3 = v2

		marketplaceOffersBanner:andThen(function(p)
			if not done then
				if p then
					sendAXCounterV2(Constants.COUNTERS.CatalogOffersBanner.fetchSucceeded)
				end
				setPayload(p)
			end
			finishOnce(done) -- inferred equivalent call
		end)
			:catch(function(err)
				if not done then
					sendAXCounterV2(Constants.COUNTERS.CatalogOffersBanner.fetchFailed)
					warn("[catalogOffersBannerStore] fetch failed:", err)
				end
				finishOnce(done) -- inferred equivalent call
			end)
		return cleanup
	end

	PurchasePromptLite.Events.purchaseCompletedEvent:Connect(function()
		if not v then
			return
		end
		if signal3(false) then
			return
		end
		fetchOffers(v, "cart")
	end)

	return {
		getPayload = signal,
		setPayload = setPayload,
		getDismissed = signal2,
		setDismissed = setDismissed,
		getHasCompletedOffersFetch = signal4,
		getOffersFetchInProgress = signal3,
		fetchOffers = fetchOffers,
		notifyPurchaseCompleted = notifyPurchaseCompleted,
	}
end

return createCatalogOffersBannerStore