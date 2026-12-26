local intervalPerformanceTracker = script:FindFirstAncestor("IntervalPerformanceTracker")
local parent = intervalPerformanceTracker.Parent

local default = require(parent.LoggingProtocol).default
local MockableProxyServices = require(parent.MockableProxyServices)
local RunService = MockableProxyServices.RunService

local result = require(intervalPerformanceTracker.Logger):new(script.Name)
local IntervalPerformanceTrackerTelemetryConfig = require(script.Parent.IntervalPerformanceTrackerTelemetryConfig)
game:DefineFastFlag("DebugPrintIntervalPerformanceTrackerResults", false)
local sendFPSStat = require(script.Parent.sendFPSStat)
local sendScrollFrameCounters = require(script.Parent.sendScrollFrameCounters)
local ScrollIntervalTracker = require(parent.ScrollIntervalTracker)
local defineFastFlag = game:DefineFastFlag("AXFixAverageFPSCasing", false)

local defineFastFlag2 = game:DefineFastFlag("AXIntervalPerformanceTrackerFPSStandardDeviation", false)

local defineFastFlag3 = game:DefineFastFlag("AXIntervalPerformanceTrackerScrollFrameCounters", false)

local defineFastFlag4 = game:DefineFastFlag("IntervalPerformanceTrackerScrollPositionSamples", false)

local defineFastFlag5 = game:DefineFastFlag("IntervalPerformanceTrackerCancelOnAppHide", false)

local FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels = require(parent.SharedFlags).FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels

local GetFIntIntervalPerformanceTrackerEventStream = require(parent.SharedFlags).GetFIntIntervalPerformanceTrackerEventStream

local randomValue = math.random(0, 1000)
local fIntIntervalPerformanceTrackerEventStream = GetFIntIntervalPerformanceTrackerEventStream()
local flag = randomValue < fIntIntervalPerformanceTrackerEventStream

local function isSessionSampled(x: number): boolean -- 1 equivalent call inferred from this helper
	return x >= 1000 or randomValue < math.max(x, fIntIntervalPerformanceTrackerEventStream)
end

local metricsTrackers = {
	averageFPS = {
		reducer = function(p)
			return {
				framesCount = if p.framesCount == nil then 0 else p.framesCount + 1,
				startTime = p.startTime or tick(),
			}
		end,
		getResult = function(p)
			local now = tick()

			if p.framesCount == nil or p.framesCount == 0 or p.startTime == nil or now == p.startTime then
				return nil
			end
			return p.framesCount / (now - p.startTime)
		end,
	},

	framesCount = {
		reducer = function(p)
			return {
				framesCount = if p.framesCount == nil then 0 else p.framesCount + 1,
			}
		end,
		getResult = function(p)
			return p.framesCount
		end,
	},
	longestFrameTime = {
		reducer = function(data)
			return {
				framesCount = if data.framesCount == nil then 0 else data.framesCount + 1,
				longestFrameTime = if data.longestFrameTime == nil or data.previousTime == nil
					then 0
					else math.max(data.longestFrameTime, tick() - data.previousTime),
				previousTime = tick(),
			}
		end,
		getResult = function(p)
			if p.framesCount < 1 then
				return nil
			end
			return p.longestFrameTime
		end,
	},
	duration = {
		reducer = function(p)
			return {
				startTime = p.startTime or tick(),
			}
		end,
		getResult = function(p)
			return tick() - p.startTime
		end,
	},
}

if defineFastFlag2 then
	metricsTrackers.standardDeviationFPS = {
		reducer = function(options)
			local now = tick()
			local framesCount = options.framesCount or 0
			local sumFPS = options.sumFPS or 0
			local sumSquaredFPS = options.sumSquaredFPS or 0

			if options.previousTime ~= nil and now > options.previousTime then
				local v = 1 / (now - options.previousTime)
				framesCount += 1
				sumFPS += v
				sumSquaredFPS += v * v
			end

			return {
				framesCount = framesCount,
				previousTime = now,
				sumFPS = sumFPS,
				sumSquaredFPS = sumSquaredFPS,
			}
		end,
		getResult = function(data): number?
			if data.framesCount == nil or data.framesCount < 1 then
				return nil
			end

			local ratio = (data.sumFPS or 0) / data.framesCount
			local ratio2 = (data.sumSquaredFPS or 0) / data.framesCount
			local clamped = math.max(ratio2 - ratio * ratio, 0)
			return math.sqrt(clamped)
		end,
	}
end

local availableMetricsEnum = {}
local keys = {}
for k, _ in metricsTrackers do
	availableMetricsEnum[k] = k
	table.insert(keys, k)
end

local FRAME_BUCKET_KEYS = if defineFastFlag3
	then require(script.Parent.ScrollFrameBands).FRAME_BUCKET_KEYS
	else {
		"under_16",
		"16_to_16_7",
		"16_7_to_17_5",
		"17_5_to_18",
		"18_to_21",
		"21_to_25",
		"over_25",
	}

local keys2 = { "rawFrameTimesMs", "rawScrollPositionSamplesCsv" }

local function bucketKeyForFrameTimeMs(x: number): string -- 1 equivalent call inferred from this helper
	if x < 16 then
		return "under_16"
	elseif x < 50 / 3 then
		return "16_to_16_7"
	elseif x < 17.5 then
		return "16_7_to_17_5"
	elseif x < 18 then
		return "17_5_to_18"
	elseif x < 21 then
		return "18_to_21"
	elseif x < 25 then
		return "21_to_25"
	end
	return "over_25"
end

local function percentile(list, p: number) -- 3 equivalent calls inferred from this helper
	local len = #list
	local v = math.ceil(p / 100 * len)
	if v < 1 then
		v = 1
	elseif v > len then
		v = len
	end
	return list[v]
end

local function roundTo(p: number, p2: number): number -- 6 equivalent calls inferred from this helper
	local v = 10 ^ p2
	return math.round(p * v) / v
end

local function appendFrameSample(frames, previousTime: number?, previousTime2: number) -- 2 equivalent calls inferred from this helper
	if previousTime ~= nil then
		table.insert(frames, (previousTime2 - previousTime) * 1000)
	end
end

local HttpService = game:GetService("HttpService")

metricsTrackers.rawFrameTimesMs = {
	reducer = function(p, previousTime: number)
		local frames = p.frames or {}
		appendFrameSample(frames, p.previousTime, previousTime) -- inferred equivalent call
		return {
			frames = frames,
			previousTime = previousTime,
		}
	end,
	getResult = function(p): string?
		if p.frames == nil or #p.frames < 1 then
			return nil
		end
		local list = {}
		for _, frame in p.frames do
			table.insert(list, roundTo(frame, 2)) -- inferred equivalent call
		end
		return HttpService:JSONEncode(list)
	end,
}

if defineFastFlag4 then
	metricsTrackers.rawScrollPositionSamplesCsv = {
		reducer = function(data, p: number, p2: number?)
			local timestampsMs = data.timestampsMs or {}
			local positionsY = data.positionsY or {}

			if data.startTime ~= nil and p2 ~= nil then
				table.insert(timestampsMs, (p - data.startTime) * 1000)
				table.insert(positionsY, p2)
			end
			return {
				timestampsMs = timestampsMs,
				positionsY = positionsY,
				startTime = data.startTime or p,
			}
		end,
		getResult = function(p): string?
			local timestampsMs = p.timestampsMs
			local positionsY = p.positionsY
			if timestampsMs == nil or positionsY == nil or #timestampsMs < 1 then
				return nil
			end
			local texts = table.create(#timestampsMs)

			for k, timestampsM in timestampsMs do
				texts[k] = `{roundTo(timestampsM, 2)},{roundTo(positionsY[k], 2)}` -- inferred equivalent call
			end
			return HttpService:JSONEncode(table.concat(texts, "\n"))
		end,
	}
end

metricsTrackers.frameTimeAvgMs = {
	reducer = function(options, previousTime: number)
		local framesCount = options.framesCount or 0
		local sumMs = options.sumMs or 0
		if options.previousTime ~= nil then
			framesCount += 1
			sumMs += (previousTime - options.previousTime) * 1000
		end
		return {
			framesCount = framesCount,
			sumMs = sumMs,
			previousTime = previousTime,
		}
	end,
	getResult = function(p)
		if p.framesCount == nil or p.framesCount < 1 then
			return nil
		end
		return p.sumMs / p.framesCount
	end,
}

metricsTrackers.frameTimeStdDevMs = {
	reducer = function(options, previousTime: number)
		local framesCount = options.framesCount or 0
		local sumMs = options.sumMs or 0
		local sumSquaredMs = options.sumSquaredMs or 0
		if options.previousTime ~= nil then
			local v = (previousTime - options.previousTime) * 1000
			framesCount += 1
			sumMs += v
			sumSquaredMs += v * v
		end
		return {
			framesCount = framesCount,
			sumMs = sumMs,
			sumSquaredMs = sumSquaredMs,
			previousTime = previousTime,
		}
	end,
	getResult = function(data): number?
		if data.framesCount == nil or data.framesCount < 1 then
			return nil
		end
		local ratio = data.sumMs / data.framesCount
		local ratio2 = data.sumSquaredMs / data.framesCount
		local clamped = math.max(ratio2 - ratio * ratio, 0)
		return math.sqrt(clamped)
	end,
}

metricsTrackers.frameTimeDistributionMs = {
	reducer = function(p, previousTime: number)
		local frames = p.frames or {}
		appendFrameSample(frames, p.previousTime, previousTime) -- inferred equivalent call
		return {
			frames = frames,
			previousTime = previousTime,
		}
	end,
	getResult = function(p): string?
		if p.frames == nil or #p.frames < 1 then
			return nil
		end
		local clone = table.clone(p.frames)
		table.sort(clone)
		return HttpService:JSONEncode({
			p50 = roundTo(percentile(clone, 50), 2), -- inferred equivalent call
			p95 = roundTo(percentile(clone, 95), 2), -- inferred equivalent call
			p99 = roundTo(percentile(clone, 99), 2), -- inferred equivalent call
		})
	end,
}

metricsTrackers.frameBuckets = {
	reducer = function(p, previousTime: number)
		local counts

		if p.counts ~= nil then
			counts = p.counts
		else
			counts = {}
			for _, frameBucketKey in FRAME_BUCKET_KEYS do
				counts[frameBucketKey] = 0
			end
		end
		if p.previousTime ~= nil then
			local v = (previousTime - p.previousTime) * 1000
			local key = bucketKeyForFrameTimeMs(v) -- inferred equivalent call

			counts[key] += 1
		end
		return {
			counts = counts,
			previousTime = previousTime,
		}
	end,
	getResult = function(p): string?
		if p.counts == nil then
			return nil
		end
		return HttpService:JSONEncode(p.counts)
	end,
}

for _, v in { "rawFrameTimesMs", "frameTimeAvgMs", "frameTimeStdDevMs", "frameTimeDistributionMs", "frameBuckets" } do
	availableMetricsEnum[v] = v
end
if defineFastFlag4 then
	availableMetricsEnum.rawScrollPositionSamplesCsv = "rawScrollPositionSamplesCsv"
end

local class = {}
class.__index = class

function class.new(
	timeout: number?,
	metricsToTrack,
	countersEnabled: boolean?,
	eventStreamEnabled: boolean?,
	extraFields,
	scrollFrame
)
	local self = {
		_metricsData = {},
		_timeout = timeout,
		_startTime = nil,
		_metricsToTrack = metricsToTrack,
		_countersEnabled = countersEnabled,
		_eventStreamEnabled = eventStreamEnabled,
		_extraFields = extraFields,
		_scrollFrame = scrollFrame,
	}
	setmetatable(self, class)
	return self
end

function class:getMetricsToTrack()
	if self._metricsToTrack and #self._metricsToTrack > 0 then
		return self._metricsToTrack
	end
	return keys
end

function class:hasReachedTimeout(): boolean
	if self._timeout ~= nil and self._startTime ~= nil then
		return tick() - self._startTime > self._timeout
	end
	return false
end

function class:updateMetrics()
	if self._startTime == nil then
		self._startTime = tick()
	end

	local now = tick()
	local y
	if defineFastFlag4 and self._scrollFrame then
		y = self._scrollFrame.CanvasPosition.Y
	end

	local metricsToTrack = self:getMetricsToTrack()
	for _, key in metricsToTrack do
		local metricsTracker = metricsTrackers[key]
		if not metricsTracker then
			continue
		end
		if not self._metricsData[key] then
			self._metricsData[key] = {}
		end
		self._metricsData[key] = metricsTracker.reducer(self._metricsData[key], now, y)
	end
end

function class:getResult()
	local result = {}
	local metricsToTrack = self:getMetricsToTrack()
	for _, key in metricsToTrack do
		local metricsTracker = metricsTrackers[key]
		if metricsTracker then
			result[key] = metricsTracker.getResult(self._metricsData[key])
		end
	end
	return result
end

local class2 = {}
class2.__index = class2

function class2.new()
	local self = {
		_metricsTrackers = metricsTrackers,
		_intervals = {},
		_renderSteppedConnection = nil,
		availableMetricsEnum = availableMetricsEnum,
	}

	setmetatable(self, class2)

	if defineFastFlag5 then
		local success, result = pcall(function()
			return MockableProxyServices.AppLifecycleObserverService
		end)
		if success and result then
			result.OnHide:Connect(function()
				table.clear(self._intervals)
				self:disconnectUnusedRenderStepped()
			end)
		end
	end

	return self
end

function class2:_updateIntervals()
	for k, interval in self._intervals do
		interval:updateMetrics()
		if interval:hasReachedTimeout() then
			self:stopAndLogTracking(k)
		end
	end
end

function class2:startTracking(
	key: string,
	timeout: number?,
	metricsToTrack,
	countersEnabled: boolean?,
	eventStreamEnabled: boolean?,
	extraFields,
	scrollFrame,
	p: number?
)
	if p ~= nil then
		if not isSessionSampled(p) then -- inferred equivalent call
			return
		end
	elseif not flag then
		return
	end

	if not self._intervals[key] then
		local interval = class.new(
			timeout, metricsToTrack, countersEnabled, eventStreamEnabled, extraFields, scrollFrame
		)
		self._intervals[key] = interval

		interval:updateMetrics()
	end

	if not self._renderSteppedConnection then
		self._renderSteppedConnection = RunService.RenderStepped:Connect(function()
			self:_updateIntervals()
		end)
	end
end

function class2:_fireStatsTracking(data, p)
	local averageFPS = data.averageFPS
	local framesCount = data.framesCount
	local longestFrameTime = data.longestFrameTime
	local intervalName = data.intervalName

	local interval = self._intervals[intervalName]

	if not interval then
		result:warning(`Missing interval {intervalName}`)
		return
	end

	local countersEnabled = interval._countersEnabled
	local eventStreamEnabled = interval._eventStreamEnabled

	local function makeStatName(p: string, intervalName: string): string -- 3 equivalent calls inferred from this helper
		return "IntervalPerformanceTracker_" .. p .. "_" .. intervalName
	end

	local function cloneWithoutBulkSamples() -- 3 equivalent calls inferred from this helper
		local clone = table.clone(data)
		for _, key in keys2 do
			clone[key] = nil
		end
		return clone
	end

	if not ((countersEnabled or eventStreamEnabled) and intervalName) then
		return
	elseif averageFPS then
		local statName = makeStatName("AverageFPS", intervalName) -- inferred equivalent call

		local metaData = if defineFastFlag4 then cloneWithoutBulkSamples() else table.clone(data) -- inferred equivalent call
		metaData.duration = averageFPS
		metaData.averageFps = if defineFastFlag then averageFPS else nil
		sendFPSStat({
			statName = statName,
			eventStreamName = intervalName,
			metaData = metaData,
			interval = averageFPS,
			excludeCounters = not countersEnabled,
			excludeEventStream = not eventStreamEnabled,
		})
	end

	if framesCount and countersEnabled then
		local statName = makeStatName("FramesCount", intervalName) -- inferred equivalent call

		local metaData = if defineFastFlag4 then cloneWithoutBulkSamples() else table.clone(data) -- inferred equivalent call
		metaData.duration = framesCount
		sendFPSStat({
			statName = statName,
			metaData = metaData,
			interval = framesCount,
		})
	end

	if longestFrameTime and interval._countersEnabled then
		local statName = makeStatName("LongestFrameTime", intervalName) -- inferred equivalent call

		local metaData = if defineFastFlag4 then cloneWithoutBulkSamples() else table.clone(data) -- inferred equivalent call
		metaData.duration = longestFrameTime
		sendFPSStat({
			statName = statName,
			metaData = metaData,
			interval = longestFrameTime,
		})
	end

	if defineFastFlag3 and countersEnabled then
		local frameBuckets = data.frameBuckets
		if frameBuckets then
			sendScrollFrameCounters({
				intervalName = intervalName,
				scrollType = data.scroll_type,
				frameBucketsJson = frameBuckets,
				scrollSeconds =
					if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels and p then p.movingSeconds else nil,

				distanceScreens =
					if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels and p then p.distanceScreens else nil,
			})
		end
	end
end

function class2:stopAndLogTracking(intervalName: string, p)
	if not flag and not self._intervals[intervalName] then
		return
	end

	local interval = self._intervals[intervalName]
	if interval then
		local result = interval:getResult()

		local data = { intervalName = intervalName }

		if interval._extraFields then
			for k, extraField in interval._extraFields do
				data[k] = extraField
			end
		end

		local count = 0
		for k, v in result do
			if v ~= nil then
				count += 1
			end
			data[k] = v
		end

		if count > 0 then
			default:logRobloxTelemetryEvent(IntervalPerformanceTrackerTelemetryConfig, nil, data)
			if game:GetFastFlag("DebugPrintIntervalPerformanceTrackerResults") then
				print("IntervalPerformanceTracker:" .. tostring(intervalName) .. " logged with results:")
				for k, v in data do
					print("\t" .. tostring(k) .. " = " .. tostring(v))
				end
			end
		end

		self:_fireStatsTracking(data, p)

		self._intervals[intervalName] = nil
	end

	self:disconnectUnusedRenderStepped()
end

function class2:cancelTracking(key: string)
	if not flag and not self._intervals[key] then
		return
	end

	self._intervals[key] = nil

	self:disconnectUnusedRenderStepped()
end

function class2:disconnectUnusedRenderStepped()
	if not next(self._intervals) and self._renderSteppedConnection then
		self._renderSteppedConnection:Disconnect()
		self._renderSteppedConnection = nil
	end
end

class2.class = class2
return class2.new()