local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)

local InExperienceOffers = require(CorePackages.Workspace.Packages.InExperienceOffers)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local LocalStore = require(Chrome.ChromeShared.Service.LocalStore)

local FFlagOfferNotifyOnGlobalIcon = SharedFlags.FFlagOfferNotifyOnGlobalIcon

local getOffersStore = InExperienceOffers.getOffersStore
local isNotificationEligible = InExperienceOffers.Utils.isNotificationEligible
local NotificationLocation = InExperienceOffers.NotificationLocation

local defineFastString = game:DefineFastString("InExperienceOfferExposureStorageKey", "InExperienceOfferExposure")

local count = game:DefineFastInt("InExperienceOfferExposureMaxStoredOffers", 50)

local offerIdSet = {}

local function loadPersistedTally()
	local loaded = LocalStore.loadForLocalPlayer(defineFastString)
	local persistedTally = {}
	if type(loaded) ~= "table" then
		return persistedTally
	end

	for k, v in loaded do
		if
			type(k) == "string"
			and type(v) == "table"
			and type(v.exposureCount) == "number"
			and type(v.lastExposureUTCTime) == "string"
		then
			persistedTally[k] = {
				exposureCount = v.exposureCount,
				lastExposureUTCTime = v.lastExposureUTCTime,
			}
		end
	end

	return persistedTally
end

local function withOldestEvicted(persistedTally)
	local keys = {}
	for key in persistedTally do
		table.insert(keys, key)
	end
	if #keys <= count then
		return persistedTally
	end

	table.sort(keys, function(a, b)
		return persistedTally[a].lastExposureUTCTime > persistedTally[b].lastExposureUTCTime
	end)

	local result = {}
	for i = 1, count do
		local key = keys[i]
		result[key] = persistedTally[key]
	end
	return result
end

local function tallyExposures(offers, offerExposureSnapshot)
	if offers == nil or offerExposureSnapshot == nil then
		return
	end

	local offerIds = {}
	for _, offer in offers do
		for _, v in offer do
			if not offerIdSet[v.offerId] and isNotificationEligible(v, offerExposureSnapshot) then
				offerIdSet[v.offerId] = true
				table.insert(offerIds, v.offerId)
			end
		end
	end
	if #offerIds == 0 then
		return
	end

	local persistedTally = loadPersistedTally()
	local lastExposureUTCTime = DateTime.now():ToIsoDate()
	for _, offerId in offerIds do
		local entry = persistedTally[offerId]
		persistedTally[offerId] = {
			exposureCount = if entry ~= nil then entry.exposureCount + 1 else 1,
			lastExposureUTCTime = lastExposureUTCTime,
		}
	end
	persistedTally = withOldestEvicted(persistedTally)
	LocalStore.storeForLocalPlayer(defineFastString, persistedTally)
end

local function useInExperienceOfferExposure()
	React.useEffect(function()
		local offersStore = getOffersStore(false)

		offersStore.hydrateOfferExposureSnapshot(loadPersistedTally())

		return Signals.createEffect(function(p)
			if FFlagOfferNotifyOnGlobalIcon then
				if offersStore.getOfferNotificationShownWithEnum(p) == NotificationLocation.None then
					return
				end
			elseif not offersStore.getIsShopAvailable(p) then
				return
			end

			tallyExposures(offersStore.getOffers(p), offersStore.getOfferExposureSnapshot(p))
		end)
	end, {})
end

return useInExperienceOfferExposure