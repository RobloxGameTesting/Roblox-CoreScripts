local TelemetryService = game:GetService("TelemetryService")
local VideoUtils = script:FindFirstAncestor("VideoUtils")

local parent = VideoUtils.Parent
local Cryo = require(parent.Cryo)
local LoggingProtocol = require(parent.LoggingProtocol)

local reportWarning = require(parent.DiscoveryAnalytics).Points.reportWarning
local t = require(parent.t)

local VideoAnalyticsTypes = require(VideoUtils.Analytics.VideoAnalyticsTypes)
local VideoEngagementEvents = require(VideoUtils.Analytics.Enums).VideoEngagementEvents

local throttlingPercentage = game:DefineFastInt("VideoEngagementEventHundredthsPercent", 0)

local v = {}

local strictInterface = t.strictInterface({
	videoAssetId = t.string,
	source = t.string,
	sourceId = t.string,
	impressionId = t.optional(t.string),
	playbackSessionId = t.optional(t.string),
	videoAssetDuration = t.optional(t.number),
	isVisible = t.optional(t.boolean),

	isAudible = t.optional(t.boolean),
	isFullscreen = t.optional(t.boolean),
	volumeLevel = t.optional(t.number),
})

local strictInterface2 = t.strictInterface({
	loadTime = t.optional(t.number),
	scrubStartTime = t.optional(t.number),
	scrubEndTime = t.optional(t.number),
	destination = t.optional(t.string),
})

local v2 = {
	eventName = "videoEngagementEvent",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 6, 25 },
	description = "Fire when video engagement event is triggered",
	links = "",
}

return {
	reportVideoAction = function(actionType, eventContext: string?, p, p2)
		local success, result = strictInterface(p)

		if not success then
			reportWarning(LoggingProtocol.default, "EventLogging", result)
		end

		if p2 then
			local success2, result2 = strictInterface2(p2)

			if not success2 then
				reportWarning(LoggingProtocol.default, "EventLogging", result2)
			end
		end

		local joined = Cryo.Dictionary.join(p, {
			videoEngagementEventType = VideoEngagementEvents.VIDEO_ACTION,
			actionType = actionType,
		}, p2 or v)

		local joined2 = Cryo.Dictionary.join(v2, { eventContext = eventContext })

		TelemetryService:LogEvent(joined2, {
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddSessionInfo,
				Enum.TelemetryStandardizedField.AddOsInfo,
			},
			customFields = joined,
		})
	end,
}