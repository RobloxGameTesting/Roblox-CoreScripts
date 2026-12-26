local parent = script.Parent

local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local FFlagDisableLegacyReportToDiag = require(parent2.SharedFlags.FFlagDisableLegacyReportToDiag)

local HttpSessionTracker = require(parent.HttpSessionTracker)
local createFetchSignal = require(parent.createFetchSignal)
local createCancelRequestHandler = require(parent.GlobalHandlers.createCancelRequestHandler)
local createNetworkStatsHandler = require(parent.GlobalHandlers.createNetworkStatsHandler)
local createGrafanaLoggingHandler = require(parent.GlobalHandlers.createGrafanaLoggingHandler)

local HttpStoreTypes = require(parent.HttpStoreTypes)

local valuesByKey = {}

local function createHTTPStore()
	return {
		fetch = function(key: string?, p)
			if key and valuesByKey[key] then
				return valuesByKey[key].getFetchSignal, valuesByKey[key].cancelRequest
			end

			local fetchSignal, fn = createFetchSignal(p)

			fetchSignal = createCancelRequestHandler(fetchSignal)

			local networkStatsHandler =
				if FFlagDisableLegacyReportToDiag then nil else createNetworkStatsHandler(fetchSignal)

			local grafanaLoggingHandler = createGrafanaLoggingHandler(fetchSignal)

			local function fn2() -- 1 equivalent call inferred from this helper
				if networkStatsHandler then
					networkStatsHandler()
				end
				grafanaLoggingHandler()
				fn()
			end
			local cancelRequest = fn2
			if key then
				local effect = Signals.createEffect(function(p)
					local signal = fetchSignal(p)
					if signal.status == "Success" or signal.status == "Failed" then
						valuesByKey[key] = nil
					end
				end)

				cancelRequest = function()
					effect()
					fn2() -- inferred equivalent call
					valuesByKey[key] = nil
				end

				valuesByKey[key] = {
					getFetchSignal = fetchSignal,
					cancelRequest = cancelRequest,
				}
			end

			return fetchSignal, cancelRequest
		end,

		cancelAll = function()
			for _, value in valuesByKey do
				value.cancelRequest()
			end
			valuesByKey = {}

			HttpSessionTracker.cancelAll()
		end,
	}
end

return createHTTPStore