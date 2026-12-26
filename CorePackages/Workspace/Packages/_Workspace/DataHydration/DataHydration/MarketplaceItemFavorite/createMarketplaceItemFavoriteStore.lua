local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DiscoveryUtils = require(parent.DiscoveryUtils)
local LuauPolyfill = require(parent.LuauPolyfill)
local logResponseError = DiscoveryUtils.logResponseError

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MarketplaceItemFavoriteStoreTypes = require(script.Parent.MarketplaceItemFavoriteStoreTypes)
local MarketplaceItemFavoriteUrlBuilder = require(script.Parent.MarketplaceItemFavoriteUrlBuilder)
local fetchMarketplaceItemFavorite = require(script.Parent.fetchMarketplaceItemFavorite)
local requestMarketplaceItemFavoriteUpdate = require(script.Parent.requestMarketplaceItemFavoriteUpdate)

local function getStatusCode(p) -- 1 equivalent call inferred from this helper
	return if type(p) == "table" then p.StatusCode else nil
end

local function createMarketplaceItemFavoriteStore(data)
	local itemType = data.itemType
	local endpointName = MarketplaceItemFavoriteUrlBuilder.getEndpointName(itemType)
	local dict = {}
	local counts = {}

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		supportsMutations = true,
		logError = function(message)
			logResponseError(endpointName, message)
		end,
		onClear = function()
			table.clear(dict)
		end,
		fetchFn = function(key: string, _)
			local count = counts[key]
			return fetchMarketplaceItemFavorite(itemType, key):andThen(function(p)
				if counts[key] ~= count then
					return dataCache.getItem(key).data(false)
				end

				return { isFavorited = p.responseBody ~= nil }
			end)
		end,
	})

	local function getServerFavorited(key: string) -- 2 equivalent calls inferred from this helper
		local data = dataCache.getItem(key).data(false)
		return if data then data.isFavorited else nil
	end

	local function showFavoriteCount(key: string, p, baselineFavorited: boolean) -- 2 equivalent calls inferred from this helper
		local baselineCount = p.baselineCount
		if baselineCount == nil or data.setFavoriteCount == nil then
			return
		end
		local v = if baselineFavorited == p.baselineFavorited then 0 elseif baselineFavorited then 1 else -1

		data.setFavoriteCount(key, math.max(0, baselineCount + v))
	end

	local function finishToggle(key: string, state, kind: string)
		dict[key] = nil
		dataResolver.clearMutation(key)
		local serverFavorited = getServerFavorited(key) -- inferred equivalent call
		if serverFavorited == nil then
			return
		end
		showFavoriteCount(key, state, serverFavorited) -- inferred equivalent call
		local onSettled = state.callbacks and state.callbacks.onSettled
		if state.hasWritten and onSettled then
			onSettled({ type = kind, isFavorited = serverFavorited })
		end
	end

	local writeDesired

	local function continueToggle(key: string, state, kind: string) -- 3 equivalent calls inferred from this helper
		if state.desired == getServerFavorited(key) then -- inferred equivalent call
			finishToggle(key, state, kind)
		else
			writeDesired(key, state)
		end
	end

	function writeDesired(key: string, state)
		local desired = state.desired
		state.isWriting = true
		state.hasWritten = true
		local onWriteStart = state.callbacks and state.callbacks.onWriteStart
		if onWriteStart then
			onWriteStart(desired)
		end

		requestMarketplaceItemFavoriteUpdate(itemType, key, desired)
			:andThen(function()
				if dict[key] ~= state then
					return
				end
				state.isWriting = false
				counts[key] = (counts[key] or 0) + 1
				dataCache.updateItem(key, { isFavorited = desired })
				continueToggle(key, state, "success") -- inferred equivalent call
			end)
			:catch(function(err)
				if dict[key] ~= state then
					return
				end
				state.isWriting = false
				logResponseError(endpointName, { StatusCode = getStatusCode(err) }) -- inferred equivalent call
				if state.desired == desired then
					finishToggle(key, state, "error")
				else
					continueToggle(key, state, "success") -- inferred equivalent call
				end
			end)
	end

	local function toggleFavorite(key: string, callbacks): boolean
		local data2 = dataResolver.getOptimisticCachedItem(key).data(false)
		if data2 == nil then
			return false
		end
		local baselineFavorited = not data2.isFavorited

		local v = dict[key]
		if v == nil then
			v = {
				desired = baselineFavorited,
				isWriting = false,
				hasWritten = false,
				baselineFavorited = data2.isFavorited,
				baselineCount = if data.getFavoriteCount then data.getFavoriteCount(key) else nil,
				callbacks = callbacks,
			}
			dict[key] = v
		else
			v.desired = baselineFavorited
			if callbacks then
				v.callbacks = callbacks
			end
		end

		dataResolver.setMutation(key, { isFavorited = baselineFavorited })
		showFavoriteCount(key, v, baselineFavorited) -- inferred equivalent call
		if not v.isWriting then
			continueToggle(key, v, "success") -- inferred equivalent call
		end
		return true
	end

	local function getFavorite(p: string)
		return dataResolver.getOptimisticCachedItem(p)
	end

	local function getAndFetchFavorite(p: string)
		return dataResolver.getOptimisticAndFetchItem(p)
	end

	return {
		getFavorite = getFavorite,
		getAndFetchFavorite = getAndFetchFavorite,
		toggleFavorite = toggleFavorite,
		updateItems = dataCache.updateItems,

		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createMarketplaceItemFavoriteStore