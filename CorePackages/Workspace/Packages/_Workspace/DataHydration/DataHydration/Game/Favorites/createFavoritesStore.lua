local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local FavoritesStoreTypes = require(script.Parent.FavoritesStoreTypes)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local fetchFavorite = require(script.Parent.fetchFavorite)
local requestFavoriteUpdate = require(script.Parent.requestFavoriteUpdate)
local Signals = require(parent.Signals)
local FavoritesUrlBuilder = require(script.Parent.FavoritesUrlBuilder)
local LuauPolyfill = require(parent.LuauPolyfill)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppDataHydrationUpdateItem = SharedFlags.FFlagLuaAppDataHydrationUpdateItem

local function createFavoritesStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		logError = function(message)
			logResponseError(FavoritesUrlBuilder.FAVORITE_URL, message)
		end,
		fetchFn = function(universeId: string, _)
			return fetchFavorite(universeId):andThen(function(p)
				local responseBody = p.responseBody
				local favoriteResponseValidator = FavoritesStoreTypes.favoriteResponseValidator(responseBody)
				if not favoriteResponseValidator then
					DiscoveryEventErrorLogger.reportError("createFavoritesStore", "Invalid favorite response", {
						universeId = universeId,
						responseBody = responseBody,
					})
					error({ StatusCode = p.responseCode })
				end
				return { isFavorited = responseBody.isFavorited }
			end)
		end,
	})

	local function updateFavorite(universeId: string, isFavorited: boolean)
		local signal, fn = Signals.createSignal(nil)

		local item = dataCache.getItem(universeId)
		local data = item.data(false)
		dataCache.updateItem(universeId, { isFavorited = isFavorited })

		requestFavoriteUpdate(universeId, isFavorited)
			:andThen(function(_)
				fn({
					type = "success",
					isFavorited = isFavorited,
				})
			end)
			:catch(function(err)
				dataCache.updateItem(universeId, data)

				local statusCode = if type(err) == "table" and err.StatusCode then err.StatusCode else nil
				local statusMessage = if type(err) == "table" and err.StatusMessage then err.StatusMessage else nil

				DiscoveryEventErrorLogger.reportError("updateFavorite", "Error updating favorite", {
					universeId = universeId,
					statusCode = statusCode,
					statusMessage = statusMessage,
				})
				logResponseError(FavoritesUrlBuilder.FAVORITE_UPDATE_URL, { StatusCode = statusCode })

				fn({
					type = "error",
					error = tostring(err),
				})
			end)

		return signal
	end

	local function clear()
		dataCache.clear()
		dataResolver.clear()
	end

	local function dispose()
		dataResolver.dispose()
	end

	return {
		fetchFavorite = dataResolver.fetchItem,
		fetchFavorites = dataResolver.fetchItems,
		getFavorite = dataResolver.getCachedItem,
		getFavorites = dataResolver.getCachedItems,
		getAndFetchFavorite = dataResolver.getAndFetchItem,
		getAndFetchFavorites = dataResolver.getAndFetchItems,

		updateFavorite = updateFavorite,
		updateItem = if FFlagLuaAppDataHydrationUpdateItem then dataCache.updateItem else nil,
		updateItems = dataCache.updateItems,

		clear = clear,
		dispose = dispose,
	}
end

return createFavoritesStore