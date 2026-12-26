local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker)
local AppChatPerfEventInfo = require(AppChat.Telemetry.AppChatPerfEventInfo)
local AppChatTTITracker = require(AppChat.Telemetry.AppChatTTITracker)
local AppChatIntervalTracker = require(AppChat.Telemetry.AppChatIntervalTracker)

local Events = AppChatPerfEventInfo.Events

local AppChatPerfTracker = {}
AppChatPerfTracker.Events = Events
AppChatPerfTracker.Milestone = AppChatTTITracker.Milestone
AppChatPerfTracker.Hooks = AppChatTTITracker.Hooks

function AppChatPerfTracker.setSharedContext(sharedContext)
	AppChatTTITracker.setSharedContext(sharedContext)
end

function AppChatPerfTracker.isActive(p, options)
	local options2 = options or {}

	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.isActive(p, options2)
	end

	return AppChatIntervalTracker.isActive(p)
end

function AppChatPerfTracker.start(p, options, p2)
	local options2 = options or {}
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.start(p, options2)
	end
	return AppChatIntervalTracker.start(p, options2, p2)
end

function AppChatPerfTracker.finish(p, options)
	local options2 = options or {}
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.finish(p, options2)
	end
	return AppChatIntervalTracker.finish(p)
end

function AppChatPerfTracker.getEventName(p)
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.getEventName(p)
	end
	return nil
end

function AppChatPerfTracker.trackMilestone(p, p2, options)
	local options2 = options or {}
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.trackMilestone(p, p2, options2)
	end
	return false
end

function AppChatPerfTracker.trackSubphase(p, p2, p3, options)
	local options2 = options or {}
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.trackSubphase(p, p2, p3, options2)
	end
	return false
end

function AppChatPerfTracker.trackRequest(p, p2, p3: string, options)
	local options2 = options or {}
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.trackRequest(p, p2, p3, options2)
	end
	return false
end

function AppChatPerfTracker.cancel(p, options)
	local options2 = options or {}
	if AppChatPerfEventInfo.isTTIEvent(p) then
		return AppChatTTITracker.cancel(p, options2)
	end
	return AppChatIntervalTracker.cancel(p)
end

return AppChatPerfTracker