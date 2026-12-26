local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local parent = InExperienceOffers.Parent

local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local createSessionScopedSignal = SignalsUtils.createSessionScopedSignal

local getAllUserOffers = require(InExperienceOffers.Api.getAllUserOffers)
local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)
local Types = require(InExperienceOffers.Types)
local MockGetAllUserOffers = require(InExperienceOffers.Mocks.MockGetAllUserOffers)
local getSecondsUntilNextExpiration = require(InExperienceOffers.Utils.getSecondsUntilNextExpiration)
local getSecondsUntilAnyKeyEmpties = require(InExperienceOffers.Utils.getSecondsUntilAnyKeyEmpties)
local isNotificationEligible = require(InExperienceOffers.Utils.isNotificationEligible)
local FeatureKey = require(InExperienceOffers.Enums.FeatureKey)
local NotificationLocation = require(InExperienceOffers.Enums.NotificationLocation)
local FFlagHideOfferNotificationsWhenShopEmpty = SharedFlags.FFlagHideOfferNotificationsWhenShopEmpty
local FFlagOffersMergeStoreResults = require(InExperienceOffers.Flags.FFlagOffersMergeStoreResults)
local FFlagUseMockUserOffers = require(InExperienceOffers.Flags.FFlagUseMockUserOffers)
local FIntOfferExpirationRefetchBufferSeconds = require(InExperienceOffers.Flags.FIntOfferExpirationRefetchBufferSeconds)
local FIntOfferExpirationRefetchJitterSeconds = require(InExperienceOffers.Flags.FIntOfferExpirationRefetchJitterSeconds)
local FIntOfferExpirationRefetchMaxCount = require(InExperienceOffers.Flags.FIntOfferExpirationRefetchMaxCount)
local FFlagOffersPerKeyExpiryRefetch = require(InExperienceOffers.Flags.FFlagOffersPerKeyExpiryRefetch)
local FFlagOffersShopScopedNotification = require(InExperienceOffers.Flags.FFlagOffersShopScopedNotification)

local function normalizePresentationData(presentationData)
	if presentationData == nil then
		return nil
	end
	local v = {}
	for _, item in presentationData do
		if item.banner ~= nil then
			v.banner = item.banner
		end
		if item.menuBadge ~= nil then
			v.menuBadge = item.menuBadge
		end
		if item.tooltip ~= nil then
			v.tooltip = item.tooltip
		end
	end
	return v
end

local function normalizeOffer(offer) -- 2 equivalent calls inferred from this helper
	return {
		offerId = offer.offerId,
		offerStatus = offer.offerStatus,
		featureKeys = offer.featureKeys,
		expirationTimeInUTC = offer.expirationTimeInUTC,
		presentationData = normalizePresentationData(offer.presentationData),
	}
end

local function bucketResponse(p)
	local result = {}
	for _, offer in p.offers do
		local offer2 = normalizeOffer(offer) -- inferred equivalent call
		for _, featureKey in offer2.featureKeys do
			local list = result[featureKey]
			if list == nil then
				list = {}
				result[featureKey] = list
			end
			table.insert(list, offer2)
		end
	end
	return result
end

local function mergeRequestedKeys(p, result, items)
	local clone = if p ~= nil then table.clone(p) else {}
	for _, item in items do
		clone[item] = result[item]
	end
	return clone
end

local function keysOf(items) -- 1 equivalent call inferred from this helper
	local keys = {}
	for key in items do
		table.insert(keys, key)
	end
	return keys
end

local function createOffersStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(nil)

	local sessionScopedSignal2, fn2 = createSessionScopedSignal(nil)

	local sessionScopedSignal3, fn3 = createSessionScopedSignal(false)

	local signal, setInExperienceShopGlobalIconAvailable = Signals.createSignal(false)

	local signal2, setIsShopAvailable = Signals.createSignal(true)

	local signal3, setShopHasItems = Signals.createSignal(true)

	local computed = Signals.createComputed(function(p): boolean
		local result = sessionScopedSignal(p)
		local result2 = sessionScopedSignal2(p)

		if result == nil or result2 == nil then
			return false
		end

		if not signal2(p) then
			return false
		end

		if FFlagHideOfferNotificationsWhenShopEmpty and not signal3(p) then
			return false
		end

		if FFlagOffersShopScopedNotification then
			local entry = result[FeatureKey.RobloxShop]
			if entry ~= nil then
				for _, v in entry do
					if isNotificationEligible(v, result2) then
						return true
					end
				end
			end
			return false
		end

		for _, v in result do
			for _, v2 in v do
				if isNotificationEligible(v2, result2) then
					return true
				end
			end
		end
		return false
	end)

	local computed2 = Signals.createComputed(function(p)
		if sessionScopedSignal3(p) then
			return NotificationLocation.None
		end

		local result = sessionScopedSignal(p)
		local result2 = sessionScopedSignal2(p)

		if result == nil or result2 == nil then
			return NotificationLocation.None
		end

		if FFlagHideOfferNotificationsWhenShopEmpty and not signal3(p) then
			return NotificationLocation.None
		end

		local result3 = signal(p)
		if not result3 and not signal2(p) then
			return NotificationLocation.None
		end

		local v
		if result3 then
			v = NotificationLocation.GlobalIcon
		else
			v = NotificationLocation.Hamburger
		end

		if FFlagOffersShopScopedNotification then
			local entry = result[FeatureKey.RobloxShop]
			if entry ~= nil then
				for _, v2 in entry do
					if isNotificationEligible(v2, result2) then
						return v
					end
				end
			end
			return NotificationLocation.None
		end

		for _, v2 in result do
			for _, v3 in v2 do
				if isNotificationEligible(v3, result2) then
					return v
				end
			end
		end
		return NotificationLocation.None
	end)

	local function hydrateOfferExposureSnapshot(p)
		if sessionScopedSignal2(false) == nil then
			fn2(p)
		end
	end

	local function markInExperienceShopOpened()
		fn3(true)
	end

	local getAllUserOffers2 = if FFlagUseMockUserOffers then MockGetAllUserOffers else getAllUserOffers
	local v
	local thread

	local count = 0

	local count2 = 0

	local scheduleExpirationRefetch

	local function cancelExpirationRefetch() -- 3 equivalent calls inferred from this helper
		if thread ~= nil then
			pcall(task.cancel, thread)
			thread = nil
		end
	end

	local function commitOffers(p)
		local byFeatureKey = {}
		for _, offer in p.offers do
			local offer2 = normalizeOffer(offer) -- inferred equivalent call
			for _, featureKey in offer2.featureKeys do
				local list = byFeatureKey[featureKey]
				if list == nil then
					list = {}
					byFeatureKey[featureKey] = list
				end
				table.insert(list, offer2)
			end
		end
		fn(byFeatureKey)
		scheduleExpirationRefetch(byFeatureKey)
	end

	local function commitMergedOffers(items, p) -- 1 equivalent call inferred from this helper
		local result = bucketResponse(p)
		local mergedRequestedKeys = mergeRequestedKeys(sessionScopedSignal(false), result, items)
		fn(mergedRequestedKeys)
		scheduleExpirationRefetch(mergedRequestedKeys)
	end

	local function expireShopOffers()
		local result = sessionScopedSignal(false)
		if result == nil or result[FeatureKey.RobloxShop] == nil then
			return
		end
		local dict = {}
		for k, v in result do
			if k ~= FeatureKey.RobloxShop then
				dict[k] = v
			end
		end
		fn(dict)
	end

	local function commitOffersIfCurrent(count: number, p) -- 3 equivalent calls inferred from this helper
		if count ~= count2 then
			return
		end
		commitOffers(p)
	end

	local function commitMergedOffersIfCurrent(count: number, items, p) -- 3 equivalent calls inferred from this helper
		if count ~= count2 then
			return
		end
		commitMergedOffers(items, p) -- inferred equivalent call
	end

	local function fetchOffers(p)
		v = p
		cancelExpirationRefetch() -- inferred equivalent call
		count2 += 1
		local thisCount = count2
		getAllUserOffers2(p)
			:andThen(function(p2)
				if FFlagOffersMergeStoreResults then
					commitMergedOffersIfCurrent(thisCount, p, p2) -- inferred equivalent call
				else
					commitOffersIfCurrent(thisCount, p2) -- inferred equivalent call
				end
			end)
			:catch(function(err)
				OffersDebugLogger.log("fetchOffers failed: " .. tostring(err))

				if thisCount == count2 then
					local result = sessionScopedSignal(false)
					if result ~= nil then
						scheduleExpirationRefetch(result)
					end
				end
			end)
	end

	local function armExpirationRefetch(p, secondsUntilAnyKeyEmpties: number)
		if count >= FIntOfferExpirationRefetchMaxCount then
			return
		end

		local duration = secondsUntilAnyKeyEmpties + FIntOfferExpirationRefetchBufferSeconds
		if FIntOfferExpirationRefetchJitterSeconds > 0 then
			duration += math.random() * FIntOfferExpirationRefetchJitterSeconds
		end
		thread = task.delay(duration, function()
			thread = nil
			count += 1
			local thisCount = count2
			getAllUserOffers2(p)
				:andThen(function(p2)
					if FFlagOffersMergeStoreResults then
						commitMergedOffersIfCurrent(thisCount, p, p2) -- inferred equivalent call
					else
						commitOffersIfCurrent(thisCount, p2) -- inferred equivalent call
					end
				end)
				:catch(function(err)
					if thisCount ~= count2 then
						return
					end
					OffersDebugLogger.log("expiration refetch failed: " .. tostring(err))

					local result = sessionScopedSignal(false)
					if result ~= nil then
						scheduleExpirationRefetch(result)
					end
				end)
		end)
	end

	local function scheduleExpirationRefetchPerKey(items) -- 1 equivalent call inferred from this helper
		cancelExpirationRefetch() -- inferred equivalent call

		local secondsUntilAnyKeyEmpties = getSecondsUntilAnyKeyEmpties(items)
		if secondsUntilAnyKeyEmpties == nil then
			return
		end

		armExpirationRefetch(keysOf(items), secondsUntilAnyKeyEmpties) -- inferred equivalent call
	end

	function scheduleExpirationRefetch(items)
		if FFlagOffersPerKeyExpiryRefetch then
			scheduleExpirationRefetchPerKey(items) -- inferred equivalent call
			return
		end
		cancelExpirationRefetch() -- inferred equivalent call

		local v2 = v
		local secondsUntilNextExpiration = getSecondsUntilNextExpiration(items)
		if v2 == nil or secondsUntilNextExpiration == nil then
			return
		end
		if count >= FIntOfferExpirationRefetchMaxCount then
			return
		end

		local duration = secondsUntilNextExpiration + FIntOfferExpirationRefetchBufferSeconds
		if FIntOfferExpirationRefetchJitterSeconds > 0 then
			duration += math.random() * FIntOfferExpirationRefetchJitterSeconds
		end
		thread = task.delay(duration, function()
			thread = nil
			count += 1
			local thisCount = count2

			getAllUserOffers2(v2)
				:andThen(function(p)
					if FFlagOffersMergeStoreResults then
						commitMergedOffersIfCurrent(thisCount, v2, p) -- inferred equivalent call
					else
						commitOffersIfCurrent(thisCount, p) -- inferred equivalent call
					end
				end)
				:catch(function(err)
					if thisCount ~= count2 then
						return
					end
					OffersDebugLogger.log("expiration refetch failed, expiring shop offers: " .. tostring(err))

					expireShopOffers()
				end)
		end)
	end

	return {
		getOffers = sessionScopedSignal,
		getOfferNotificationShown = computed,
		getOfferNotificationShownWithEnum = computed2,
		getOfferExposureSnapshot = sessionScopedSignal2,
		getHasInExperienceShopOpened = sessionScopedSignal3,
		getIsInExperienceShopGlobalIconAvailable = signal,
		getIsShopAvailable = signal2,
		getShopHasItems = signal3,
		fetchOffers = fetchOffers,
		hydrateOfferExposureSnapshot = hydrateOfferExposureSnapshot,
		markInExperienceShopOpened = markInExperienceShopOpened,
		setInExperienceShopGlobalIconAvailable = setInExperienceShopGlobalIconAvailable,
		setIsShopAvailable = setIsShopAvailable,
		setShopHasItems = setShopHasItems,
	}
end

return createOffersStore