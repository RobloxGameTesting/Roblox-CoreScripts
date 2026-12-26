local TelemetryService = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("PregameSwitchHoldTelemetryThrottleHundredthsPercent", 10000)

local v = {
	eventName = "pregame_switch_hold_started",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 12, 7 },
	description = "Counter for the pre-game loading screen starting to hold a deferred join's swap into the game",
}

local v2 = {
	eventName = "pregame_switch_hold_ended",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 12, 7 },
	description = "Counter for holds ending, by endReason (released, or screen_hidden while still blocked). Started minus ended counts holds the app closed during.",
}

local v3 = {
	eventName = "pregame_switch_hold_duration_ms",
	backends = { "RobloxTelemetryStat" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 12, 7 },
	description = "Duration in ms that the pre-game loading screen held a deferred join's swap, by endReason",
}

local function logHoldStarted()
	TelemetryService:LogCounter(v, {}, 1)
end

local function logHoldEnded(endReason: string, p: number)
	local v = { customFields = { endReason = endReason } }
	TelemetryService:LogCounter(v2, v, 1)
	TelemetryService:LogStat(v3, v, p)
end

return {
	logHoldStarted = logHoldStarted,
	logHoldEnded = logHoldEnded,
}