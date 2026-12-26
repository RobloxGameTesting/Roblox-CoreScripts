local createFollowAttributionReporter = require(script.Parent.createFollowAttributionReporter)

local TelemetryService = game:GetService("TelemetryService")
local function logEvent(a, b)
	TelemetryService:LogEvent(a, b)
end

return {
	Surface = {
		Profile = "Profile",
		Moments = "Moments",
	},
	Source = { MomentsFeed = "MomentsFeed" },
	reportFollowSuccess = createFollowAttributionReporter(logEvent),
}