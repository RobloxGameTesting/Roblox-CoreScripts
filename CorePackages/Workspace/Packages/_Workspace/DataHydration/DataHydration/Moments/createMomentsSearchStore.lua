local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local fetchSearchMoments = require(script.Parent.Requests.fetchSearchMoments)
local Promise = require(parent.Promise)

local function createMomentsSearchStore(p)
	local dataCache = createDataCache()
	local count = 0
	local flag = false
	local currentValue
	local dataResolver = createDataResolver({
		cache = dataCache,
		replaceItems = true,

		fetchFn = function(_)
			return Promise.reject("Search results must be fetched through searchAsync")
		end,
	})
	local set = {}
	local function cancelPendingRequests() -- 2 equivalent calls inferred from this helper
		local previousSet = set
		set = {}
		for k in previousSet do
			k()
		end
	end
	local function reset() -- 1 equivalent call inferred from this helper
		count += 1
		currentValue = nil
		cancelPendingRequests() -- inferred equivalent call
		dataResolver.clear()
	end
	local fn = DataHydrationUtils.observeLocalPlayerUserId(reset)

	return {
		searchAsync = function(p2: string, p3: string?)
			assert(not flag, "Search store is disposed")

			local flag2 = p3 ~= nil and currentValue == nil
			if flag2 then
				p3 = nil
			end
			if p3 == nil then
				reset() -- inferred equivalent call
				currentValue = p2
			else
				assert(p2 == currentValue, "A new query requires an empty search cursor")
			end
			local thisCount = count
			local localPlayerUserId = DataHydrationUtils.getLocalPlayerUserId()
			local promise = HttpClient.asPromise(fetchSearchMoments(p2, p3, p))
			local function cancel()
				promise:cancel()
			end
			set[cancel] = true
			local success, message = promise:await()
			set[cancel] = nil
			if not success then
				if flag2 and thisCount == count then
					currentValue = nil
				end
				error(message)
			end
			assert(
				not flag and thisCount == count and localPlayerUserId == DataHydrationUtils.getLocalPlayerUserId(),
				"Search request was superseded"
			)

			message.reset = if flag2 then true else nil
			local momentsByMomentId = {}
			for _, moment in message.moments do
				momentsByMomentId[moment.momentId] = moment
			end
			dataCache.replaceItems(momentsByMomentId)
			return message
		end,
		getMoment = function(p: string)
			if flag then
				return nil
			end
			return dataResolver.getCachedItem(p).data(false)
		end,
		dispose = function()
			if flag then
				return
			end
			flag = true
			count += 1
			cancelPendingRequests() -- inferred equivalent call
			fn()
			dataResolver.dispose()
		end,
	}
end

return createMomentsSearchStore