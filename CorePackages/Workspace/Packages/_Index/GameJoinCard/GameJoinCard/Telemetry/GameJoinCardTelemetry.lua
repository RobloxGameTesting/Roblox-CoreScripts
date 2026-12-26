local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local throttlingPercentage = game:DefineFastInt("MobileGameJoinCardBannerLoadCounterThrottleHundredthsPercent", 10000)

local v = {
	eventName = "mobileGameJoinCardBannerLoad",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 5, 14 },
	description = "MobileGameJoinCard banner image resolution outcomes; status custom field is one of Success / NotFound / Fallback / Failed.",
}

local statusSet = {
	Success = true,
	NotFound = true,
	Fallback = true,
	Failed = true,
}

local function logBannerLoadResult(status: string)
	if not statusSet[status] then
		return
	end

	LoggingProtocol.default:logRobloxTelemetryCounter(v, nil, { status = status })
end

local throttlingPercentage2 = game:DefineFastInt("GameJoinCardActionsResolveStatThrottleHundredthsPercent", 10000)

local v2 = {
	eventName = "gameJoinCardActionsResolve",
	backends = { LoggingProtocol.TelemetryBackends.Stats },
	throttlingPercentage = throttlingPercentage2,
	lastUpdated = { 2026, 10, 5 },
	links = "",
	description = "Milliseconds a visible join card waited on JoinUserActions. status is Ready or Failed. surface is mobile or desktop.",
}

local statusSet2 = {
	Ready = true,
	Failed = true,
}

local function logActionsResolved(p: number, status: string, surface: string)
	if not statusSet2[status] then
		return
	end

	LoggingProtocol.default:logRobloxTelemetryStat(v2, math.max(0, math.floor(p)), {
		status = status,
		surface = surface,
	})
end

return {
	logBannerLoadResult = logBannerLoadResult,
	logActionsResolved = logActionsResolved,
}