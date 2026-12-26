local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local IntervalPerformanceTracker = require(parent.IntervalPerformanceTracker).IntervalPerformanceTracker
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local Lumberyak = require(parent.Lumberyak)
local logger = Lumberyak.Logger.new(nil, "ExpChatPerfTracker")

local ExpChatPerfEventConfig = require(script.Parent.ExpChatPerfEventConfig)
local EventTypes = ExpChatPerfEventConfig.EventTypes
local Events = ExpChatPerfEventConfig.Events
local EventConfig = ExpChatPerfEventConfig.EventConfig

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local ScrollIntervalTracker = require(parent.ScrollIntervalTracker)
local FFlagExpChatMigrateScrollIntervalTracker = require(ChatUIPrimitives.Flags.FFlagExpChatMigrateScrollIntervalTracker)
local FFlagExpChatPerfTrackerTabName = require(ChatUIPrimitives.Flags.FFlagExpChatPerfTrackerTabName)

local ExpChatPerfTracker = {}

function ExpChatPerfTracker.start(debugName, p, p2): boolean
	local v = EventConfig[debugName] or {}
	if v.type == EventTypes.TTI then
		v.onStart(p)
		TimeToInteractiveTracker.trackStart(v.baseName)
		if FFlagExpChatPerfTrackerTabName and p2 and p2.tabName then
			TimeToInteractiveTracker.updateMetadata(v.baseName, { page = p2.tabName })
		end
		return true
	elseif v.type == EventTypes.Interval then
		if not v.canStart(p) then
			return false
		end

		IntervalPerformanceTracker:cancelTracking(v.name)
		v.onStart(p)
		if FFlagExpChatPerfTrackerTabName and p2 then
			IntervalPerformanceTracker:startTracking(
				v.name,
				nil,
				v.intervalMetrics,
				true,
				true,
				p2
			)
		else
			IntervalPerformanceTracker:startTracking(v.name, nil, v.intervalMetrics, true, true)
		end
		return true
	end
	logger:warning(`ExpChatPerfTracker.start: unknown event type for event: {debugName}`)
	return false
end

function ExpChatPerfTracker.finish(debugName, p, p2)
	local v = EventConfig[debugName] or {}
	if v.type == EventTypes.TTI then
		if not v.canFinish(p) then
			return
		end
		if FFlagExpChatPerfTrackerTabName and p2 and p2.tabName then
			TimeToInteractiveTracker.updateMetadata(v.baseName, { page = p2.tabName })
		end
		TimeToInteractiveTracker.trackEnd(v.baseName)
	elseif v.type == EventTypes.Interval then
		if not v.canFinish(p) then
			return
		end
		if FFlagExpChatPerfTrackerTabName and p2 then
			logger:warning("Unable to update finished interval extra fields")
		end
		v.onFinish(p)
		IntervalPerformanceTracker:stopAndLogTracking(v.name)
	else
		logger:warning(`ExpChatPerfTracker.finish: unknown event type for event: {debugName}`)
	end
end

function ExpChatPerfTracker.cancel(key, p)
	local v = EventConfig[key] or {}
	if v.type == EventTypes.TTI then
		TimeToInteractiveTracker.resetEvent(v.baseName)
	elseif v.type == EventTypes.Interval then
		v.onFinish(p)
		IntervalPerformanceTracker:cancelTracking(v.name)
	else
		logger:warning(`ExpChatPerfTracker.cancel: unknown event type for event: {key}`)
	end
end

function ExpChatPerfTracker.cancelAll()
	for k, _ in EventConfig do
		ExpChatPerfTracker.cancel(k)
	end
end

ExpChatPerfTracker.Events = Events
function ExpChatPerfTracker.startChatWindowScrollInterval(debugName, p, p2, p3)
	local v = { debugName = debugName }
	local function fn(p)
		return ExpChatPerfTracker.start(debugName, p, p3)
	end
	local function fn2(p)
		ExpChatPerfTracker.finish(debugName, p)
	end
	if FFlagExpChatMigrateScrollIntervalTracker then
		return ScrollIntervalTracker.createScrollIntervalTracker(fn, fn2, p, p2, v)
	end
	return SocialLuaAnalytics.Performance.createScrollIntervalTracker(fn, fn2, p, p2, v)
end

return ExpChatPerfTracker