local SocialStopwatch = script:FindFirstAncestor("SocialStopwatch")
local parent = SocialStopwatch.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default

local throttlingPercentage = game:DefineFastInt("SocialStopwatchTelementyThrottleHundrethsPercent", 10000)

return {
	eventName = "SocialStopwatchTelementy",
	backends = { default.TelemetryBackends.Points },

	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 24, 5, 6 },
	description = "Report errors with using the Social Time Stopwatch Library.",
	links = "",
}