local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local timeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local intervalPerformanceTracker = require(parent.IntervalPerformanceTracker).IntervalPerformanceTracker

local list = { "duration", "averageFPS", "longestFrameTime" }

local defineFastFlag = game:DefineFastFlag("TextChannelWindowPerfTrackingEnabled", false)
local v

local valuesByKey = {}
local valuesByKey2 = {}

local TextChannelWindowPerfTracker = {}

local function toStatNameComponent(text: string) -- 4 equivalent calls inferred from this helper
	return (string.gsub(text, "[^%w_%-%.]", "_"))
end

local function isEnabled() -- 6 equivalent calls inferred from this helper
	if v ~= nil then
		return v
	end
	return defineFastFlag
end

function TextChannelWindowPerfTracker.withTrackers(a, b)
	timeToInteractiveTracker = a
	intervalPerformanceTracker = b
end

function TextChannelWindowPerfTracker._setEnabledForTesting(flag: boolean?)
	v = flag
end

function TextChannelWindowPerfTracker.startMountTTI(text: string)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	timeToInteractiveTracker.trackStart("TextChannelWindow_MountTTI_" .. toStatNameComponent(text)) -- inferred equivalent call
end

function TextChannelWindowPerfTracker.finishMountTTI(text: string)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	timeToInteractiveTracker.trackEnd("TextChannelWindow_MountTTI_" .. toStatNameComponent(text)) -- inferred equivalent call
end

local function sendIntervalName(text: string) -- 4 equivalent calls inferred from this helper
	return "TextChannelWindow_MessageSendToRenderInterval_" .. toStatNameComponent(text) -- inferred equivalent call
end

local function receiveIntervalName(text: string) -- 4 equivalent calls inferred from this helper
	return "TextChannelWindow_MessageReceiveToRenderInterval_" .. toStatNameComponent(text) -- inferred equivalent call
end

function TextChannelWindowPerfTracker.startSendInterval(id: string, text: string)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	local value = valuesByKey[text]
	local timestamp = value ~= nil and value.timestamp or 0
	if value ~= nil and value.id ~= nil and timestamp + 5 > os.clock() then
		return
	end
	valuesByKey[text] = { id = id, timestamp = os.clock() }
	local result = sendIntervalName(text) -- inferred equivalent call
	intervalPerformanceTracker:cancelTracking(result)
	intervalPerformanceTracker:startTracking(result, nil, list, true, true)
end

function TextChannelWindowPerfTracker.startReceiveInterval(id: string, text: string)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	local value = valuesByKey2[text]
	local timestamp = value ~= nil and value.timestamp or 0
	if value ~= nil and value.id ~= nil and timestamp + 5 > os.clock() then
		return
	end
	valuesByKey2[text] = { id = id, timestamp = os.clock() }
	local receiveIntervalName2 = receiveIntervalName(text) -- inferred equivalent call
	intervalPerformanceTracker:cancelTracking(receiveIntervalName2)
	intervalPerformanceTracker:startTracking(receiveIntervalName2, nil, list, true, true)
end

function TextChannelWindowPerfTracker.finishMessageIntervals(id: string)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	for k, value in valuesByKey do
		if value.id == id then
			valuesByKey[k] = {}
			intervalPerformanceTracker:stopAndLogTracking(sendIntervalName(k)) -- inferred equivalent call
		end
	end
	for k, value in valuesByKey2 do
		if value.id == id then
			valuesByKey2[k] = {}
			intervalPerformanceTracker:stopAndLogTracking(receiveIntervalName(k)) -- inferred equivalent call
		end
	end
end

function TextChannelWindowPerfTracker.cancelForChannel(text: string)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	if valuesByKey[text] then
		valuesByKey[text] = {}
		intervalPerformanceTracker:cancelTracking(sendIntervalName(text)) -- inferred equivalent call
	end
	if valuesByKey2[text] then
		valuesByKey2[text] = {}
		intervalPerformanceTracker:cancelTracking(receiveIntervalName(text)) -- inferred equivalent call
	end
end

function TextChannelWindowPerfTracker.cancelAll()
	for k in valuesByKey do
		intervalPerformanceTracker:cancelTracking(sendIntervalName(k)) -- inferred equivalent call
	end
	for k in valuesByKey2 do
		intervalPerformanceTracker:cancelTracking(receiveIntervalName(k)) -- inferred equivalent call
	end
	valuesByKey = {}
	valuesByKey2 = {}
end

return TextChannelWindowPerfTracker