local parent = script.Parent.Parent

local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local Http = require(parent2.Http)

local GreenlistedEndpointsForLogging = Http.Logger.GreenlistedEndpointsForLogging
local HttpStoreTypes = require(parent.HttpStoreTypes)

local function createGrafanaLoggingHandler(callback)
	return Signals.createEffect(function(p)
		local result = callback(p)
		if result.status == "Success" then
			GreenlistedEndpointsForLogging.sendStatusCodeCounter(
				result.config.Url,
				result.response.StatusCode
			)
		end
	end)
end

return createGrafanaLoggingHandler