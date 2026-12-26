local DiscoveryUtils = script:FindFirstAncestor("DiscoveryUtils")
local parent = DiscoveryUtils.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default

local throttlingPercentage = game:DefineFastInt("DiscoveryResponseErrorEventHundredthsPercent", 0)

local v = {
	eventName = "DiscoveryResponse_Error",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 24, 12, 2 },
	description = "Response errors for discovery network requests",
}

local function getStatusCode(p) -- 1 equivalent call inferred from this helper
	local statusCode
	if typeof(p) == "table" then
		statusCode = tostring(p.StatusCode)
	end

	return statusCode or "unknown"
end

local function logResponseError(endpoint_name: string, p, object)
	if object == nil then
		object = default
	end
	assert(object, "LoggingProtocol must exist")

	object:logRobloxTelemetryCounter(v, 1, {
		endpoint_name = endpoint_name,
		status_code = getStatusCode(p), -- inferred equivalent call
	})
end

return logResponseError