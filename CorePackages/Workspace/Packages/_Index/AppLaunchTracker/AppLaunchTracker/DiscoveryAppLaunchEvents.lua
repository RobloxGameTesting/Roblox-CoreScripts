local AppLaunchTracker = script:FindFirstAncestor("AppLaunchTracker")
local parent = AppLaunchTracker.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local AppLaunchTrackerTypes = require(script.Parent.AppLaunchTrackerTypes)

local throttlingPercentage = game:DefineFastInt("DiscoveryAppLaunchMilestonesHundredthsPercent", 0)
local throttlingPercentage2 = game:DefineFastInt("DiscoveryAppLaunchErrorHundredthsPercent", 0)

local v = {
	eventName = "DiscoveryAppLaunch_Milestones",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 24, 11, 4 },
	description = "App launch rodux actions",
	links = "",
}

local v2 = {
	eventName = "DiscoveryAppLaunch_Error",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	throttlingPercentage = throttlingPercentage2,
	lastUpdated = { 24, 11, 4 },
	description = "Error related to discovery app launch metric tracking",
}

local function reportStatsforMilestone(
	object,
	milestone: string,
	p: string,
	durationMs: number,
	items,
	numTilesInit: number,
	numTileRenders: number,
	numFeedItems: number,
	numFeedRenders: number,
	totalSduiDurationMs: number
)
	assert(object, "LoggingProtocol must exist")

	if throttlingPercentage > 0 then
		local dict = ({})
		dict.milestone = milestone
		dict.milestoneSpan = `{p}-{milestone}`
		dict.durationMs = durationMs
		dict.numTilesInit = numTilesInit
		dict.numTileRenders = numTileRenders
		dict.numFeedItems = numFeedItems
		dict.numFeedRenders = numFeedRenders
		dict.totalSduiDurationMs = totalSduiDurationMs

		for k, item in items do
			dict[k] = item
		end

		object:logRobloxTelemetryEvent(v, { Enum.TelemetryStandardizedField.AddOsInfo }, dict)
	end
end

local function reportError(object, errorTag: string)
	object:logRobloxTelemetryCounter(v2, 1, { errorTag = errorTag })
end

return {
	reportStatsforMilestone = reportStatsforMilestone,
	reportError = reportError,
}