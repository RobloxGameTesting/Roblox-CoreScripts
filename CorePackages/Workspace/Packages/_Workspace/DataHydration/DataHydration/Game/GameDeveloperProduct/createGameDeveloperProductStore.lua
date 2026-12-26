local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)

local DiscoveryUtils = require(parent.DiscoveryUtils)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local GameDeveloperProductStoreTypes = require(script.Parent.GameDeveloperProductStoreTypes)
local fetchGameDeveloperProductStatuses = require(script.Parent.fetchGameDeveloperProductStatuses)

local function buildStatusesKey(a: string, b: string): string -- 1 equivalent call inferred from this helper
	return a .. "|" .. b
end

local function createGameDeveloperProductStore()
	local dataCache = createDataCache()

	local dataCache2 = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache2,
		supportsMultiGet = false,
		logError = function(err)
			local statusCode = if type(err) == "table" and err.StatusCode then err.StatusCode else nil
			logResponseError("game-transactions/v1/receipts", { StatusCode = statusCode })
			DiscoveryEventErrorLogger.reportError(
				"GameDeveloperProductStore",
				"Failed to fetch developer product statuses",
				{ err = tostring(err) }
			)
		end,
		fetchFn = function(text: string, p)
			local match, match2 = string.match(text, "^(.-)|(.+)$")
			if match == nil or match2 == nil then
				return Promise.reject("Invalid developer product statuses key: " .. tostring(text))
			end

			return fetchGameDeveloperProductStatuses.fetch(match, match2)
				:andThen(function(p2)
					local dict = {}
					for k, pendingReceiptCount in p2.counts do
						dict[k] = { pendingReceiptCount = pendingReceiptCount }
					end

					local data = p and p.data(false)
					if data and data.counts then
						for k in data.counts do
							if p2.counts[k] == nil then
								dict[k] = { pendingReceiptCount = 0 }
							end
						end
					end
					if next(dict) ~= nil then
						dataCache.updateItems(dict)
					end
					return p2
				end)
		end,
	})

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
		getGameDeveloperProductInfo = dataCache.getItem,
		updateGameDeveloperProductInfos = dataCache.updateItems,
		fetchStatuses = function(a: string, b: string)
			dataResolver.fetchItem(buildStatusesKey(a, b)) -- inferred equivalent call
		end,
		clear = clear,
		dispose = dispose,
	}
end

return createGameDeveloperProductStore