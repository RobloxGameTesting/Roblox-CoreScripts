local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local result = require(AppChat.Logger):new("AppChatPerf")
local IntervalPerformanceTracker = require(parent.IntervalPerformanceTracker).IntervalPerformanceTracker

local AppChatPerfEvent = require(AppChat.Telemetry.AppChatPerfEvent)
local AppChatPerfEventInfo = require(AppChat.Telemetry.AppChatPerfEventInfo)
local AppChatTTITracker = require(AppChat.Telemetry.AppChatTTITracker)

local list = { "duration", "averageFPS", "longestFrameTime" }
local list2 = {
	"duration",
	"averageFPS",
	"framesCount",
	"longestFrameTime",
	"frameTimeAvgMs",
	"frameTimeStdDevMs",
	"frameTimeDistributionMs",
	"frameBuckets",

	"rawFrameTimesMs",
	"rawScrollPositionSamplesCsv",
}

local dict = {}

local function canStartInterval(key)
	local parentTTI = AppChatPerfEventInfo.getParentTTI(key)
	local ttiPage = AppChatPerfEventInfo.getTTIPage(parentTTI)

	if not AppChatTTITracker.isInteractive(parentTTI) then
		return false, ttiPage .. "_not_interactive"
	end

	local interactiveTimestamp = AppChatTTITracker.getInteractiveTimestamp(parentTTI)
	if interactiveTimestamp and os.clock() - interactiveTimestamp < 0.5 then
		return false, ttiPage .. "_interactive_settling_delay"
	end

	return true, nil
end

local function getMetricsToTrack(key) -- 1 equivalent call inferred from this helper
	if key == AppChatPerfEvent.ScrollConversationList or key == AppChatPerfEvent.ScrollMessageList then
		return list2
	end
	return list
end

local AppChatIntervalTracker = {}

function AppChatIntervalTracker.start(key, _, p): boolean
	local intervalName = AppChatPerfEventInfo.getIntervalName(key)

	local success, result2 = canStartInterval(key)
	if not success then
		result:debug("Perf start ignored: {} (reason={})", key, result2 or "unknown")
		return false
	end

	result:debug("Interval Start: {}", intervalName)
	IntervalPerformanceTracker:startTracking(
		intervalName,
		nil,
		getMetricsToTrack(key), -- inferred equivalent call
		true,
		true,
		nil,
		p
	)
	dict[key] = true
	return true
end

function AppChatIntervalTracker.finish(key): boolean
	local intervalName = AppChatPerfEventInfo.getIntervalName(key)
	if not dict[key] then
		return false
	end
	result:debug("Interval Stop: {}", intervalName)
	IntervalPerformanceTracker:stopAndLogTracking(intervalName)
	dict[key] = false
	return true
end

function AppChatIntervalTracker.cancel(key): boolean
	local intervalName = AppChatPerfEventInfo.getIntervalName(key)
	if not dict[key] then
		return false
	end
	result:debug("Interval Cancel: {}", intervalName)
	IntervalPerformanceTracker:cancelTracking(intervalName)
	dict[key] = false
	return true
end

function AppChatIntervalTracker.isActive(key): boolean
	return dict[key] == true
end

function AppChatIntervalTracker.cancelIntervalsForTTI(p, p2: string)
	local intervals = AppChatPerfEventInfo.getIntervalsForTTI(p)
	for _, interval in intervals do
		if dict[interval] then
			local intervalName = AppChatPerfEventInfo.getIntervalName(interval)
			result:debug("Canceling interval ({}): {}", p2, intervalName)
			IntervalPerformanceTracker:cancelTracking(intervalName)
			dict[interval] = false
		end
	end
end

AppChatTTITracker.setOnConversationSwitch(function(p)
	AppChatIntervalTracker.cancelIntervalsForTTI(p, "conversation_switch")
end)

return AppChatIntervalTracker