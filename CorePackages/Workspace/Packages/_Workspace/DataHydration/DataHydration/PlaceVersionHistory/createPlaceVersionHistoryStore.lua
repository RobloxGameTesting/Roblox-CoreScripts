local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchPlaceVersionHistory = require(script.Parent.fetchPlaceVersionHistory)
local PlaceVersionHistoryStoreTypes = require(script.Parent.PlaceVersionHistoryStoreTypes)

local function createPlaceVersionHistoryStore(options)
	local options2 = options or {}
	local v = {
		network = options2.network,
		baseUrl = options2.baseUrl,
		developBaseUrl = options2.developBaseUrl,
	}

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchPlaceVersionHistory.fetchHistory(p, v)
	end)

	local singleEntityResolver2 = createSingleEntityResolver(function(p: number)
		return fetchPlaceVersionHistory.fetchHistory(p, v, { isPublished = true, pageSize = 1 }):andThen(function(p)
			return { placeVersion = p.placeVersions[1] }
		end)
	end, {
		resolver = { replaceItems = true },
	})
	local function fetchPageHistory(p: number, p2)
		return fetchPlaceVersionHistory.fetchHistory(p, v, p2)
			:andThen(function(p3)
				singleEntityResolver.update(p, p3)
				return p3
			end)
	end

	local fetchingMoreHistorySignals = {}

	local promise = Promise.resolve()

	local function getFetchingMoreHistorySignal(key: number) -- 2 equivalent calls inferred from this helper
		local fetchingMoreHistorySignal = fetchingMoreHistorySignals[key]
		if fetchingMoreHistorySignal == nil then
			local signal, setIsFetching = Signals.createSignal(false)
			fetchingMoreHistorySignal = {
				getIsFetching = signal,
				setIsFetching = setIsFetching,
			}
			fetchingMoreHistorySignals[key] = fetchingMoreHistorySignal
		end
		return fetchingMoreHistorySignal
	end

	local function getIsFetchingMoreHistory(p: number)
		return getFetchingMoreHistorySignal(p).getIsFetching -- inferred equivalent call
	end

	local function fetchMoreHistory(p: number, cursor: string)
		local data = singleEntityResolver.get(p).data(false)
		local fetchingMoreHistorySignal = getFetchingMoreHistorySignal(p) -- inferred equivalent call
		if
			data == nil
			or not data.hasMore
			or data.nextCursor ~= cursor
			or cursor == ""
			or fetchingMoreHistorySignal.getIsFetching(false)
		then
			return promise
		end
		fetchingMoreHistorySignal.setIsFetching(true)

		local promise2 = fetchPlaceVersionHistory.fetchHistory(p, v, {
			cursor = cursor,
			pageSize = fetchPlaceVersionHistory.DEFAULT_HISTORY_PAGE_SIZE,
		}):andThen(function(data2)
			if singleEntityResolver.get(p).data(false) == data then
				singleEntityResolver.cache.replaceItem(tostring(p), {
					hasMore = data2.hasMore and data2.nextCursor ~= cursor,
					nextCursor = data2.nextCursor,
					placeVersions = Cryo.List.join(data.placeVersions or {}, data2.placeVersions or {}),
				})
			end
		end)

		promise2:finally(function()
			fetchingMoreHistorySignal.setIsFetching(false)
		end)
		return promise2
	end

	local function revertVersion(p: number, assetId: number, assetVersionNumber: number)
		return fetchPlaceVersionHistory.revertVersion(assetId, assetVersionNumber, v)
			:andThen(function(_)
				singleEntityResolver.fetch(p)
				return {
					assetId = assetId,
					assetVersionNumber = assetVersionNumber,
				}
			end)
			:catch(function(message)
				error(message)
			end)
	end

	local function rollbackPlace(p: number, p2: number, p3: string?, flag: boolean?)
		return fetchPlaceVersionHistory.rollbackPlace(p, p2, p3, flag, v)
			:andThen(function(p4)
				singleEntityResolver.fetch(p)
				return p4
			end)
			:catch(function(message)
				error(message)
			end)
	end

	local function addVersionNote(p: number, version: string, p2)
		return fetchPlaceVersionHistory.addVersionNote(p, version, p2, v)
			:andThen(function(p3)
				local result = singleEntityResolver.get(p)
				local data = result.data(false)
				if data == nil or typeof(data.placeVersions) ~= "table" then
					return p3
				end
				local placeVersions = {}
				for k, placeVersion in data.placeVersions do
					if placeVersion.version == version then
						local placeVersion2 = ({})
						for k2, v in placeVersion do
							placeVersion2[k2] = v
						end
						placeVersion2.title = p2.title
						placeVersion2.description = p2.description
						placeVersions[k] = placeVersion2
					else
						placeVersions[k] = placeVersion
					end
				end
				singleEntityResolver.cache.replaceItem(tostring(p), {
					hasMore = data.hasMore,
					nextCursor = data.nextCursor,
					placeVersions = placeVersions,
				})
				return p3
			end)
	end

	local function clear()
		singleEntityResolver.clear()
		singleEntityResolver2.clear()
	end

	local function dispose()
		singleEntityResolver.dispose()
		singleEntityResolver2.dispose()
	end

	return {
		getHistory = singleEntityResolver.get,
		fetchHistory = singleEntityResolver.fetch,
		getAndFetchHistory = singleEntityResolver.getAndFetch,
		updateHistory = singleEntityResolver.update,
		fetchPageHistory = fetchPageHistory,
		fetchMoreHistory = fetchMoreHistory,
		getIsFetchingMoreHistory = getIsFetchingMoreHistory,
		getLiveVersion = singleEntityResolver2.get,
		fetchLiveVersion = singleEntityResolver2.fetch,
		getAndFetchLiveVersion = singleEntityResolver2.getAndFetch,

		revertVersion = revertVersion,
		rollbackPlace = rollbackPlace,
		addVersionNote = addVersionNote,
		clear = clear,
		dispose = dispose,
	}
end

return createPlaceVersionHistoryStore