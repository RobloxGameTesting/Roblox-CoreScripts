local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local fetchUserMoments = require(script.Parent.Requests.fetchUserMoments)

local function paramsKey(targetUserId: number, cursor: string?): string -- 2 equivalent calls inferred from this helper
	return HttpService:JSONEncode({
		targetUserId = targetUserId,
		hasCursor = cursor ~= nil,
		cursor = cursor or "",
	})
end

local function createMomentsUserStore(options)
	local options2 = options or {}
	local dict = {}

	local promises = {}

	local targetUserIds = {}
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(key: string, _)
			local entry = dict[key]
			if entry == nil then
				return Promise.reject(`Missing user moments request params for {key}`)
			end
			return HttpClient.asPromise(fetchUserMoments(entry.targetUserId, entry.cursor, options2.network))
		end,
	})

	local function setParams(targetUserId: number, cursor: string?) -- 3 equivalent calls inferred from this helper
		local paramsKey2 = paramsKey(targetUserId, cursor) -- inferred equivalent call
		dict[paramsKey2] = {
			targetUserId = targetUserId,
			cursor = cursor,
		}
		return paramsKey2
	end

	local function getCachedUserMoments(targetUserId: number, cursor: string?)
		return dataResolver.getCachedItem(setParams(targetUserId, cursor)) -- inferred equivalent call
	end

	local function fetchUserMomentsItem(targetUserId: number, cursor: string?)
		return dataResolver.fetchItem(setParams(targetUserId, cursor)) -- inferred equivalent call
	end

	local function getAndFetchUserMoments(targetUserId: number, cursor: string?)
		return dataResolver.getAndFetchItem(setParams(targetUserId, cursor)) -- inferred equivalent call
	end

	local function getUserMoments(targetUserId: number, cursor: string?)
		local key = paramsKey(targetUserId, cursor) -- inferred equivalent call
		local promise = promises[key]
		if promise ~= nil then
			return promise
		end
		local promise2 = HttpClient.asPromise(fetchUserMoments(targetUserId, cursor, options2.network))
		promises[key] = promise2
		targetUserIds[key] = targetUserId
		promise2:catch(function()
			promises[key] = nil
			targetUserIds[key] = nil
		end)
		return promise2
	end

	local function getFreshUserMoments(p: number, userId: string?)
		return HttpClient.asPromise(fetchUserMoments(p, userId, options2.network))
	end

	local signal, fn = Signals.createSignal(0)

	local signal2, fn2 = Signals.createSignal({})

	local function prependPendingUserMoment(key: number, moment, startedAtClock: number?)
		local clone = table.clone(signal2(false))
		local clone2 = table.clone(clone[key] or {})
		table.insert(clone2, 1, { moment = moment, startedAtClock = startedAtClock })
		clone[key] = clone2
		fn2(clone)
	end

	local function removePendingUserMoment(key: number, momentId: string)
		local clone = table.clone(signal2(false))
		local entry = clone[key]
		if entry == nil then
			return
		end
		local list = {}
		for _, v in entry do
			if v.moment.momentId ~= momentId then
				table.insert(list, v)
			end
		end
		clone[key] = if #list > 0 then list else nil
		fn2(clone)
	end

	local function resolvePendingUserMoment(key: number, momentId: string, publishedMoment): boolean
		local clone = table.clone(signal2(false))
		local v = clone[key] or {}
		local foundKey
		local feedItemId = publishedMoment.recommendationMetadata.feedItemId
		for k, v2 in v do
			if v2.moment.momentId == momentId then
				foundKey = k
			elseif v2.publishedMoment ~= nil then
				local publishedMoment2 = v2.publishedMoment

				if
					publishedMoment2.momentId == publishedMoment.momentId
					or feedItemId ~= nil
						and feedItemId ~= ""
						and publishedMoment2.recommendationMetadata.feedItemId == feedItemId
				then
					return false
				end
			end
		end

		if foundKey == nil or v[foundKey].status == "Moderated" then
			return false
		end
		local clone2 = table.clone(v)
		local clone3 = table.clone(v[foundKey])
		clone3.publishedMoment = publishedMoment
		clone2[foundKey] = clone3
		clone[key] = clone2
		fn2(clone)
		return true
	end

	local function setPendingUserMomentStatus(key: number, momentId: string, status): boolean
		local entry = signal2(false)[key]
		if entry == nil then
			return false
		end
		for k, v in entry do
			if v.moment.momentId == momentId then
				if v.publishedMoment ~= nil or v.status == "Moderated" then
					return false
				end
				local clone = table.clone(signal2(false))
				local clone2 = table.clone(entry)
				local clone3 = table.clone(v)
				clone3.status = status
				clone2[k] = clone3
				clone[key] = clone2
				fn2(clone)
				return true
			end
		end
		return false
	end

	local function setPendingUserMomentCorrelationId(key: number, momentId: string, correlationId: string): boolean
		local entry = signal2(false)[key]
		if entry == nil then
			return false
		end
		for k, v in entry do
			if v.moment.momentId == momentId then
				local clone = table.clone(signal2(false))
				local clone2 = table.clone(entry)
				local clone3 = table.clone(v)
				clone3.correlationId = correlationId
				clone2[k] = clone3
				clone[key] = clone2
				fn2(clone)
				return true
			end
		end
		return false
	end

	local function evictUserMoments(p: number) -- 1 equivalent call inferred from this helper
		for k, targetUserId in targetUserIds do
			if targetUserId == p then
				promises[k] = nil
				targetUserIds[k] = nil
			end
		end
	end

	local function invalidateUser(p: number)
		evictUserMoments(p) -- inferred equivalent call
		fn(signal(false) + 1)
	end

	local function clear()
		fn2({})
		dict = {}
		promises = {}
		targetUserIds = {}
		dataResolver.clear()
	end

	local function dispose()
		fn2({})
		dict = {}
		promises = {}
		targetUserIds = {}
		dataResolver.dispose()
	end

	return {
		getUserMoments = getUserMoments,
		getFreshUserMoments = getFreshUserMoments,
		getCachedUserMoments = getCachedUserMoments,
		fetchUserMoments = fetchUserMomentsItem,
		getAndFetchUserMoments = getAndFetchUserMoments,
		evictUserMoments = evictUserMoments,
		invalidateUser = invalidateUser,
		getUserMomentsVersion = signal,
		getPendingUserMoments = signal2,
		prependPendingUserMoment = prependPendingUserMoment,
		removePendingUserMoment = removePendingUserMoment,
		resolvePendingUserMoment = resolvePendingUserMoment,
		setPendingUserMomentStatus = setPendingUserMomentStatus,
		setPendingUserMomentCorrelationId = setPendingUserMomentCorrelationId,
		clear = clear,
		dispose = dispose,
	}
end

return createMomentsUserStore