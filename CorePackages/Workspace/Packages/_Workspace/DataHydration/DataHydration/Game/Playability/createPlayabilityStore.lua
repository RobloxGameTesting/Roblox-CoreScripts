local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Dash = require(parent.Dash)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local fetchPlayability = require(script.Parent.fetchPlayability)
local PlayabilityStoreTypes = require(script.Parent.PlayabilityStoreTypes)

local DiscoveryUtils = require(parent.DiscoveryUtils)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger

local GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds = require(parent.SharedFlags).GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds

local fIntLuaAppThrottleRefreshPlayabilityIntervalSeconds = GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds()

local function createPlayabilityStore()
	local dataCache = createDataCache(fIntLuaAppThrottleRefreshPlayabilityIntervalSeconds)
	local dataResolver = createDataResolver({
		cache = dataCache,
		logError = function(data)
			if type(data) == "table" then
				if data.responseCode then
					logResponseError("v1/games/multiget-playability-status", {
						StatusCode = tonumber(data.responseCode),
					})
				end
				if data.errorType and data.errorMessage then
					DiscoveryEventErrorLogger.reportError(data.errorType, data.errorMessage, data.customFields)
				end
			else
				DiscoveryEventErrorLogger.reportError("FetchPlayabilityError", tostring(data))
			end
		end,
		fetchFn = function(p)
			local universeIds = Dash.keys(p)
			return fetchPlayability(universeIds)
				:andThen(function(p)
					if not p or not p.responseBody then
						error({
							responseCode = p and p.responseCode,
							errorType = "FetchPlayabilityResponseError",
							errorMessage = p and "Missing response body" or "No response",
							customFields = { universeIds = universeIds },
						})
					end

					local playabilityResponseValidator, errorMessage = PlayabilityStoreTypes.playabilityResponseValidator(p.responseBody)
					if not playabilityResponseValidator then
						error({
							responseCode = p.responseCode,
							errorType = "FetchPlayabilityResponseInvalidInterface",
							errorMessage = errorMessage,
							customFields = { universeIds = universeIds },
						})
					end

					local result = {}
					local responseBody = p.responseBody
					for _, v in responseBody do
						result[tostring(v.universeId)] = {
							isPlayable = v.isPlayable,
							playabilityStatus = v.playabilityStatus,
						}
					end

					return result
				end)
				:catch(function(message)
					error(message)
				end)
		end,
	})

	return {
		fetchPlayability = dataResolver.fetchItem,
		getPlayability = dataResolver.getCachedItem,
		getAndFetchPlayability = dataResolver.getAndFetchItem,

		updatePlayability = dataCache.updateItem,
		updatePlayabilities = dataCache.updateItems,

		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createPlayabilityStore