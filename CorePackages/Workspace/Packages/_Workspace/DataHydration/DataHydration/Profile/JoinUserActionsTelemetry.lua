local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local throttlingPercentage = game:DefineFastInt("JoinUserActionsFetchCounterThrottleHundredthsPercent", 10000)

local v = {
	eventName = "joinUserActionsFetch",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 9, 30 },
	description = "JoinUserActions request outcomes; status custom field is Success or Failed.",
}

local statusSet = {
	Success = true,
	Failed = true,
}

local function logFetchResult(status: string)
	if not statusSet[status] then
		return
	end

	LoggingProtocol.default:logRobloxTelemetryCounter(v, nil, { status = status })
end

return { logFetchResult = logFetchResult }