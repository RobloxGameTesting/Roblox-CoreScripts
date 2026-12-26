-- 12 of 12 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent

local console = require(Packages.Shared).console
local exports = {}

local SchedulerPriorities = require(script.Parent.SchedulerPriorities)

local ScheduleFeatureFlags = require(script.Parent.SchedulerFeatureFlags)
local enableProfiling = ScheduleFeatureFlags.enableProfiling

local runIdCounter = 0
local mainThreadIdCounter = 0

local eventLogSize = 0
local eventLogBuffer
local eventLog
local eventLogIndex = 1

local function logEvent(entries)
	if eventLog ~= nil then
		eventLogIndex += #entries
		if eventLogIndex + 1 > eventLogSize then
			eventLogSize *= 2
			if eventLogSize > 524288 then
				console.error(
					"Scheduler Profiling: Event log exceeded maximum size. Don't forget to call `stopLoggingProfilingEvents()`."
				)

				exports.stopLoggingProfilingEvents()
				return
			end
			local newEventLog = {}
			table.insert(newEventLog, eventLog)
			eventLogBuffer = newEventLog
			eventLog = newEventLog
		end
		table.insert(eventLog, entries)
	end
end

function exports.startLoggingProfilingEvents()
	eventLogSize = 131072
	eventLogBuffer = {}
	eventLog = eventLogBuffer
	eventLogIndex = 1
end

function exports.stopLoggingProfilingEvents()
	local buffer = eventLogBuffer
	eventLogSize = 0

	eventLogBuffer = nil
	eventLog = nil
	eventLogIndex = 1
	return buffer
end

function exports.markTaskStart(task, ms: number)
	if enableProfiling and eventLog ~= nil then
		logEvent({ 1, ms * 1000, task.id, task.priorityLevel })
	end
end

function exports.markTaskCompleted(task, ms: number)
	if enableProfiling and eventLog ~= nil then
		logEvent({ 2, ms * 1000, task.id })
	end
end

function exports.markTaskCanceled(task, ms: number)
	if enableProfiling and eventLog ~= nil then
		logEvent({ 4, ms * 1000, task.id })
	end
end

function exports.markTaskErrored(task, ms: number)
	if enableProfiling and eventLog ~= nil then
		logEvent({ 3, ms * 1000, task.id })
	end
end

function exports.markTaskRun(task, ms: number)
	if enableProfiling then
		runIdCounter += 1

		if eventLog ~= nil then
			logEvent({ 5, ms * 1000, task.id, runIdCounter })
		end
	end
end

function exports.markTaskYield(task, ms: number)
	if enableProfiling and eventLog ~= nil then
		logEvent({ 6, ms * 1000, task.id, runIdCounter })
	end
end

function exports.markSchedulerSuspended(ms: number)
	if enableProfiling then
		mainThreadIdCounter += 1

		if eventLog ~= nil then
			logEvent({ 7, ms * 1000, mainThreadIdCounter })
		end
	end
end

function exports.markSchedulerUnsuspended(ms: number)
	if enableProfiling and eventLog ~= nil then
		logEvent({ 8, ms * 1000, mainThreadIdCounter })
	end
end

return exports