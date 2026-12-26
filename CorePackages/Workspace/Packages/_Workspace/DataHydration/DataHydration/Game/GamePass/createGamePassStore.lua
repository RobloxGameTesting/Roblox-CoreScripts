local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DiscoveryUtils = require(parent.DiscoveryUtils)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local Signals = require(parent.Signals)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local GamePassStoreTypes = require(script.Parent.GamePassStoreTypes)
local GamePassUrlBuilder = require(script.Parent.GamePassUrlBuilder)
local fetchGamePasses = require(script.Parent.fetchGamePasses)
local requestRevokeGamePassOwnership = require(script.Parent.requestRevokeGamePassOwnership)

local function createGamePassStore()
	local dataCache = createDataCache()

	local dataCache2 = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache2,
		supportsMultiGet = false,
		logError = function(err)
			local statusCode = if type(err) == "table" and err.StatusCode then err.StatusCode else nil
			logResponseError("game-passes/v1/universes/.../game-passes", { StatusCode = statusCode })
			DiscoveryEventErrorLogger.reportError("GamePassStore", "Failed to fetch game passes", {
				err = tostring(err),
			})
		end,
		fetchFn = function(p: string, _)
			return fetchGamePasses(p):andThen(function(p)
				local result = {}

				for _, gamePass in p.gamePasses do
					local id = tostring(gamePass.id)
					table.insert(result, id)
					dataCache.updateItems({ [id] = gamePass })
				end

				return result
			end)
		end,
	})

	local function revokeOwnership(passId: string)
		local signal, fn = Signals.createSignal(nil)

		local function readInfo() -- 4 equivalent calls inferred from this helper
			return dataCache.getItem(passId).data(false)
		end

		local info
		local info2 = readInfo() -- inferred equivalent call
		if info2 and info2.isOwned == true then
			dataCache.updateItem(passId, { id = info2.id, isOwned = false })
			info = readInfo() -- inferred equivalent call
		end

		local function markRevoked()
			local info = readInfo() -- inferred equivalent call
			if info and info.isOwned == true then
				dataCache.updateItem(passId, { id = info.id, isOwned = false })
			end
			fn({ type = "success" })
		end

		requestRevokeGamePassOwnership(passId):andThen(function()
			markRevoked()
		end, function(value)
			local statusCode = if type(value) == "table" and value.StatusCode then value.StatusCode else nil

			if statusCode == 409 then
				markRevoked()
				return
			end

			if info ~= nil and readInfo() == info then -- inferred equivalent call
				dataCache.updateItem(passId, { id = info.id, isOwned = true })
			end

			local statusMessage
			if type(value) == "table" and value.StatusMessage then
				statusMessage = value.StatusMessage
			elseif type(value) == "string" then
				statusMessage = value
			end

			logResponseError(GamePassUrlBuilder.REVOKE_OWNERSHIP_ENDPOINT, { StatusCode = statusCode })
			DiscoveryEventErrorLogger.reportError("GamePassStore", "Failed to revoke game pass ownership", {
				passId = passId,
				statusCode = statusCode,
				statusMessage = statusMessage,
				httpError = if type(value) == "table" and value.HttpError then tostring(value.HttpError) else nil,
			})

			fn({
				type = "error",
				errorType = "NetworkError",
				statusCode = statusCode,
				statusMessage = statusMessage,
			})
		end)

		return signal
	end

	local function clear()
		dataCache2.clear()
		dataResolver.clear()
		dataCache.clear()
	end

	local function dispose()
		dataResolver.dispose()
		dataCache.dispose()
	end

	return {
		getPassesForUniverse = dataResolver.getCachedItem,
		getAndFetchPassesForUniverse = dataResolver.getAndFetchItem,
		fetchPassesForUniverse = dataResolver.fetchItem,
		getGamePassInfo = dataCache.getItem,
		updateGamePassInfo = dataCache.updateItem,
		updateGamePassInfos = dataCache.updateItems,
		updateUniversePasses = dataCache2.updateItems,
		revokeOwnership = revokeOwnership,
		clear = clear,
		dispose = dispose,
	}
end

return createGamePassStore