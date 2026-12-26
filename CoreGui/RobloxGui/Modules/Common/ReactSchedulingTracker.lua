local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")

local defineFastInt = game:DefineFastInt("ReactSchedulingTracker", 0)
local defineFastInt2 = game:DefineFastInt("ReactSchedulingTrackerPeriodMs", 30000)
local telemetryServiceMemoryCPUInfoEnabled = game:GetEngineFeature("TelemetryServiceMemoryCPUInfoEnabled")
local FStringReactSchedulingContext = require(CorePackages.Workspace.Packages.SharedFlags).FStringReactSchedulingContext
local text = game:DefineFastString("ReactSchedulingPercentiles", "10,50,95,99")
local defineFastInt3 = game:DefineFastInt("ReactSchedulingKllSketchMaxSize", 200)
local defineFastFlag = game:DefineFastFlag("DebugReactSchedulingEnableErrorEvents", false)
local defineFastFlag2 = game:DefineFastFlag("ReactSchedulingTrackerLayoutEffects", false)
local defineFastFlag3 = game:DefineFastFlag("ReactSchedulingTrackerDataModelUpdate", false)
local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")
local defineFastFlag4 = game:DefineFastFlag("EnableCorescriptExecutionTime", false)
local scriptPlusExecutionTimeEnabled = game:GetEngineFeature("ScriptPlusExecutionTimeEnabled")

function applicationId(): number?
	local AppStorageService = game:GetService("AppStorageService")
	if not AppStorageService then
		return nil
	end

	local appInstallationId = AppStorageService:GetItem("AppInstallationId")
	local typeName = typeof(appInstallationId)

	if typeName == "number" then
		return tonumber(appInstallationId) or nil
	end

	if typeName == "string" then
		if string.len(appInstallationId) <= 0 then
			return nil
		end

		local result = string.len(tostring(10000))

		return tonumber(string.sub(appInstallationId, -result))
	end
	return nil
end

local flag = defineFastInt > 0
local flag2 = true
local flag3 = true

if not flag then
	flag3 = false
	flag2 = false
end

local v = math.random(0, 10000)
local result = applicationId()
if result ~= nil then
	v = (result + 1409) % 10000
end

local flag4 = v < defineFastInt

if not flag4 then
	flag3 = false
	flag2 = false
end

local TelemetryService = game:GetService("TelemetryService")
local mutedError = require(CorePackages.Workspace.Packages.Loggers).mutedError
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local ReactReconciler = require(CorePackages.Packages.ReactReconciler)
local InExperiencePerformance = require(CorePackages.Workspace.Packages.InExperiencePerformance)
local KllSketch = InExperiencePerformance.KllSketch

local parts = string.split(text)
local CorePackages2 = game:GetService("CorePackages")
local DeviceTier = require(CorePackages2.Workspace.Packages.Devices).DeviceTier

local schedulingProfiler = ReactRoblox.schedulingProfiler
local profilerEventTypes = schedulingProfiler.profilerEventTypes

local _ = {
	Idle = "Idle",
	Render = "Render",
	Commit = "Commit",
	PassiveEffects = "PassiveEffects",
}

local function getCurrentTimeMs(): number -- 16 equivalent calls inferred from this helper
	return os.clock() * 1000
end

local deviceMemoryTier = DeviceTier.GetDeviceMemoryTier()

local class = {}
class.__index = class

function class.new(frameReporter, rootReporter)
	return setmetatable({
		frameReporter = frameReporter,
		rootReporter = rootReporter,
		currentState = "Idle",
		timerStartMs = 0,
		layoutTimerStartMs = if defineFastFlag2 then 0 else nil,
		rootUpdateInProgress = false,
		rootUpdateTime = {
			tag = "RootUpdateTime",
			RenderMs = 0,
			CommitMs = 0,
			LayoutEffectsMs = if defineFastFlag2 then 0 else nil,
			StartTimeMs = 0,
		},
		rootPassiveEffectsTime = { tag = "RootPassiveEffectsTime", PassiveEffectsMs = 0 },
		renderLevel = 0,

		states = {
			Idle = function(state, p: number): string?
				if p == profilerEventTypes.RenderStart then
					state.timerStartMs = getCurrentTimeMs() -- inferred equivalent call
					if not state.rootUpdateInProgress then
						state.rootUpdateInProgress = true
						state.rootUpdateTime = {
							tag = "RootUpdateTime",
							RenderMs = 0,
							CommitMs = 0,
							LayoutEffectsMs = if defineFastFlag2 then 0 else nil,
							StartTimeMs = getCurrentTimeMs(), -- inferred equivalent call
						}
					end
					return "Render"
				elseif p == profilerEventTypes.PassiveEffectsStart then
					state.timerStartMs = getCurrentTimeMs() -- inferred equivalent call
					state.rootPassiveEffectsTime = {
						tag = "RootPassiveEffectsTime",
						PassiveEffectsMs = 0,
					}
					return "PassiveEffects"
				elseif p == profilerEventTypes.CommitStart then
					state.timerStartMs = getCurrentTimeMs() -- inferred equivalent call
					return "Commit"
				end

				return nil
			end,

			Render = function(data, p: number): string
				if p == profilerEventTypes.RenderYield or p == profilerEventTypes.RenderStop then
					local difference = getCurrentTimeMs() - data.timerStartMs -- inferred equivalent call
					data.rootUpdateTime.RenderMs += difference
					data.frameReporter(difference)
					return "Idle"
				end

				mutedError("Invalid event in Render: " .. p)
				return "Idle"
			end,

			Commit = function(state, p: number, p2): string?
				if p == profilerEventTypes.CommitStop then
					if state.renderLevel > 0 then
						if defineFastFlag2 and state.renderLevel == 1 then
							state.rootUpdateTime.LayoutEffectsMs += getCurrentTimeMs() - state.layoutTimerStartMs -- inferred equivalent call
						end

						state.renderLevel -= 1
						return nil
					end

					local difference = getCurrentTimeMs() - state.timerStartMs -- inferred equivalent call
					state.rootUpdateTime.CommitMs += difference
					state.frameReporter(difference)
					state.rootReporter(state.rootUpdateTime, p2)
					state.rootUpdateInProgress = false
					return "Idle"
				elseif p == profilerEventTypes.RenderStart then
					state.renderLevel += 1
					if defineFastFlag2 and state.renderLevel == 1 then
						state.layoutTimerStartMs = getCurrentTimeMs() -- inferred equivalent call
					end
					return nil
				elseif
					defineFastFlag2
					and (p == profilerEventTypes.LayoutEffectsStart or p == profilerEventTypes.PassiveEffectsStart)
				then
					if state.renderLevel == 0 then
						state.layoutTimerStartMs = getCurrentTimeMs() -- inferred equivalent call
					end
					return nil
				elseif
					defineFastFlag2
					and (p == profilerEventTypes.LayoutEffectsStop or p == profilerEventTypes.PassiveEffectsStop)
				then
					if state.renderLevel == 0 then
						state.rootUpdateTime.LayoutEffectsMs += getCurrentTimeMs() - state.layoutTimerStartMs -- inferred equivalent call
					end
					return nil
				elseif p ~= profilerEventTypes.RenderYield then
					return nil
				end

				mutedError("Invalid event in Commit: " .. p)
				return "Idle"
			end,

			PassiveEffects = function(data, passiveEffectsStop: number, p): string
				if passiveEffectsStop == profilerEventTypes.PassiveEffectsStop then
					local difference = getCurrentTimeMs() - data.timerStartMs -- inferred equivalent call
					data.rootPassiveEffectsTime.PassiveEffectsMs += difference
					data.frameReporter(difference)
					data.rootReporter(data.rootPassiveEffectsTime, p)
					return "Idle"
				end

				mutedError("Invalid event in PassiveEffects: " .. passiveEffectsStop)
				return "Idle"
			end,
		},
	}, class)
end

function class:transition(p: number, p2)
	local currentState = self.currentState
	local currentState2 = self.states[currentState](self, p, p2)
	if currentState2 then
		self.currentState = currentState2
	end
end

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddPlaceId,
	Enum.TelemetryStandardizedField.AddUniverseId,
	Enum.TelemetryStandardizedField.AddOsInfo,
	Enum.TelemetryStandardizedField.AddSessionInfo,
}
if telemetryServiceMemoryCPUInfoEnabled then
	standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddOsInfo,
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddMemoryInfo,
		Enum.TelemetryStandardizedField.AddCpuInfo,
	}
end
if telemetryServicePlaySessionInfoEnabled then
	table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddPlaySessionId)
end

local v2 = {
	eventName = "ReactSessionSummary",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ReactSessionSummaryEventThrottleHunderedthsPercent", 0),
	lastUpdated = { 2025, 7, 10 },
	description = "Summary of React performance over a game session",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local v3
if defineFastFlag then
	v3 = {
		eventName = "ReactSessionErrorEvent",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("DebugReactSessionErrorEventThrottleHunderedthsPercent", 0),
		lastUpdated = { 2025, 8, 7 },
		description = "Summary of React performance over a game session",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
	}
end

local v4 = {
	eventName = "ReactPeriodSummary",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ReactPeriodSummaryEventThrottleHunderedthsPercent", 0),
	lastUpdated = { 2025, 2, 18 },
	description = "Summary of React performance over a period",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local v5 = {
	eventName = "ReactPeriod",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 18 },
	description = "Stats for React performance over a period",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local v6 = {
	eventName = "ReactFrameCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2025, 2, 18 },
	description = "Frame counts for React performance over a period",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local v7 = {
	eventName = "ReactRootSummary",
	backends = { "EventIngest" },
	lastUpdated = { 2025, 2, 18 },
	throttlingPercentage = game:DefineFastInt("ReactRootSummaryEventThrottleHunderedthsPercent2", 0),
	description = "Summary of React performance for a root",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local v8 = {
	eventName = "ReactRootTaskCount",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2025, 2, 18 },
	description = "Task counts for React performance for a root over a period",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local v9 = {
	eventName = "ReactRootUpdate",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 18 },
	description = "Task stats for individual React root updates, all in milliseconds",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/3321660204/React+Profiler+Metric+Issues+and+Path+Forward#New-Metrics-%E2%9C%A8",
}

local class2 = {}
class2.__index = class2

function class2.new(context: string?)
	local sketches = {}
	local sketches2 = {}
	local sketches3 = {}
	local v = {}
	local v10 = {}
	local v11 = {}
	sketches.all = KllSketch.new(defineFastInt3)
	sketches2.all = KllSketch.new(defineFastInt3)
	sketches3.all = KllSketch.new(defineFastInt3)
	if defineFastFlag then
		v.all = {}
		v10.all = {}
		v11.all = {}
	end

	local self = setmetatable({
		started = false,
		periodStartMs = 0,
		reactFrameTimeMs = 0,
		frameMetrics = {
			totalFrameCount = 0,
			reactFrameCount = 0,
			totalReactTimeMs = 0,
			totalCorescriptTimeMs = 0,
			maxReactFrameTimeMs = 0,
			allFrameHistogram = { 0, 0, 0, 0 },
			reactFrameHistogram = { 0, 0, 0, 0 },
			reactDropChangeHistogram = { 0, 0, 0, 0 },
		},
		rootsMetrics = {},
		sessionMetrics = {
			updateTime = {
				sketches = sketches,
				allData = if defineFastFlag then v else {},
				numRoots = 1,
			},
			commitTime = {
				sketches = sketches2,
				allData = if defineFastFlag then v10 else {},
				numRoots = 1,
			},
			timeToUpdate = {
				sketches = sketches3,
				allData = if defineFastFlag then v11 else {},
				numRoots = 1,
			},
			timePerFrame = {
				sketch = KllSketch.new(defineFastInt3),
				allData = {},
			},
			timePerReactFrame = {
				sketch = KllSketch.new(defineFastInt3),
				allData = {},
			},
		},
		context = context,
	}, class2)

	self.schedulerStateMachine = class.new(function(amount)
		self:addToFrame(amount)
	end, function(a, b)
		self:trackSessionSketches(a, b)
		if flag3 then
			self:reportRoot(a, b)
		end
	end)

	return self
end

function class2:start()
	self.started = true
	self:resetState()

	schedulingProfiler.registerProfilerEventCallback(function(p: number, p2)
		self.schedulerStateMachine:transition(p, p2)
	end)

	RunService.Heartbeat:Connect(function(dt)
		self:processFrame(dt * 1000)
		self.reactFrameTimeMs = 0
		local currentTimeMs = getCurrentTimeMs() -- inferred equivalent call
		if currentTimeMs - self.periodStartMs > defineFastInt2 then
			if flag2 then
				self:reportPeriod()
			end
			self:resetState()
		end
	end)
end

function class2:resetState()
	self.periodStartMs = getCurrentTimeMs() -- inferred equivalent call
	self.frameMetrics = {
		totalFrameCount = 0,
		reactFrameCount = 0,
		totalReactTimeMs = 0,
		totalCorescriptTimeMs = 0,
		maxReactFrameTimeMs = 0,
		allFrameHistogram = { 0, 0, 0, 0 },
		reactFrameHistogram = { 0, 0, 0, 0 },
		reactDropChangeHistogram = { 0, 0, 0, 0 },
	}
	self.rootsMetrics = {}
end

function class2:getRootName(p)
	local rootName = "Unknown"
	if p then
		if p.containerInfo.Name ~= "Folder" then
			rootName = p.containerInfo.Name
		elseif p.current and p.current.child and p.current.child.memoizedProps then
			for k, _ in p.current.child.memoizedProps do
				if typeof(k) == "string" then
					rootName = k
					break
				end
			end
		end
	end
	return rootName
end

function class2:addToFrame(amount)
	self.reactFrameTimeMs += amount
end

function class2:trackSessionSketches(data, p)
	if not self.sessionMetrics then
		return
	end

	local rootName = self:getRootName(p)

	if data.tag == "RootUpdateTime" then
		local timeMsDifference = getCurrentTimeMs() - data.StartTimeMs -- inferred equivalent call

		if defineFastFlag then
			table.insert(self.sessionMetrics.updateTime.allData.all, data.RenderMs + data.CommitMs)
			table.insert(self.sessionMetrics.commitTime.allData.all, data.CommitMs)
			table.insert(self.sessionMetrics.timeToUpdate.allData.all, timeMsDifference)
		end

		self.sessionMetrics.updateTime.sketches.all:insert(data.RenderMs + data.CommitMs)
		self.sessionMetrics.commitTime.sketches.all:insert(data.CommitMs)
		self.sessionMetrics.timeToUpdate.sketches.all:insert(timeMsDifference)

		if not self.sessionMetrics.updateTime.sketches[rootName] then
			self.sessionMetrics.updateTime.sketches[rootName] = KllSketch.new(defineFastInt3)
			if defineFastFlag then
				self.sessionMetrics.updateTime.allData[rootName] = {}
			end
			self.sessionMetrics.updateTime.numRoots += 1
		end
		self.sessionMetrics.updateTime.sketches[rootName]:insert(data.RenderMs + data.CommitMs)
		if defineFastFlag then
			table.insert(self.sessionMetrics.updateTime.allData[rootName], data.RenderMs + data.CommitMs)
		end

		if not self.sessionMetrics.commitTime.sketches[rootName] then
			self.sessionMetrics.commitTime.sketches[rootName] = KllSketch.new(defineFastInt3)
			if defineFastFlag then
				self.sessionMetrics.commitTime.allData[rootName] = {}
			end
			self.sessionMetrics.commitTime.numRoots += 1
		end
		self.sessionMetrics.commitTime.sketches[rootName]:insert(data.CommitMs)
		if defineFastFlag then
			table.insert(self.sessionMetrics.commitTime.allData[rootName], data.CommitMs)
		end

		if not self.sessionMetrics.timeToUpdate.sketches[rootName] then
			self.sessionMetrics.timeToUpdate.sketches[rootName] = KllSketch.new(defineFastInt3)
			if defineFastFlag then
				self.sessionMetrics.timeToUpdate.allData[rootName] = {}
			end
			self.sessionMetrics.timeToUpdate.numRoots += 1
		end
		self.sessionMetrics.timeToUpdate.sketches[rootName]:insert(timeMsDifference)
		if defineFastFlag then
			table.insert(self.sessionMetrics.timeToUpdate.allData[rootName], timeMsDifference)
		end
	end
end

function class2:reportRoot(data, p)
	local rootName = self:getRootName(p)
	if not self.rootsMetrics[rootName] then
		self.rootsMetrics[rootName] = {
			update_count = 0,
			layout_effects_count = if defineFastFlag2 then 0 else nil,
			render_total_time_ms = 0,
			commit_total_time_ms = 0,
			layout_effects_total_time_ms = if defineFastFlag2 then 0 else nil,
			data_model_update_total_time_ms = if defineFastFlag2 and defineFastFlag3 then 0 else nil,
			max_render_time_ms = 0,
			max_commit_time_ms = 0,
			max_update_time_ms = 0,
			max_layout_effects_time_ms = if defineFastFlag2 then 0 else nil,
			max_data_model_update_time_ms = if defineFastFlag2 and defineFastFlag3 then 0 else nil,
			passive_effects_count = 0,
			passive_effects_total_time_ms = 0,
			max_passive_effects_time_ms = 0,
			total_time_to_update_ms = 0,
			max_time_to_update_ms = 0,
		}
	end

	local rootsMetric = self.rootsMetrics[rootName]

	if data.tag == "RootPassiveEffectsTime" then
		TelemetryService:LogStat(
			v9,
			{
				customFields = {
					rootName = rootName,
					deviceTier = deviceMemoryTier,
					updateType = "PassiveEffects",
					context = self.context,
				},
			},
			data.PassiveEffectsMs
		)
		rootsMetric.passive_effects_count += 1
		rootsMetric.passive_effects_total_time_ms += data.PassiveEffectsMs
		if data.PassiveEffectsMs > rootsMetric.max_passive_effects_time_ms then
			rootsMetric.max_passive_effects_time_ms = data.PassiveEffectsMs
		end
	elseif data.tag == "RootUpdateTime" then
		local max_time_to_update_ms = getCurrentTimeMs() - data.StartTimeMs -- inferred equivalent call
		TelemetryService:LogStat(
			v9,
			{
				customFields = {
					rootName = rootName,
					deviceTier = deviceMemoryTier,
					updateType = "TimeToComplete",
					context = self.context,
				},
			},
			max_time_to_update_ms
		)
		rootsMetric.total_time_to_update_ms += max_time_to_update_ms
		if max_time_to_update_ms > rootsMetric.max_time_to_update_ms then
			rootsMetric.max_time_to_update_ms = max_time_to_update_ms
		end

		TelemetryService:LogStat(
			v9,
			{
				customFields = {
					rootName = rootName,
					deviceTier = deviceMemoryTier,
					updateType = "RenderAndCommit",
					context = self.context,
				},
			},
			data.RenderMs + data.CommitMs
		)
		TelemetryService:LogStat(
			v9,
			{
				customFields = {
					rootName = rootName,
					deviceTier = deviceMemoryTier,
					updateType = "Commit",
					context = self.context,
				},
			},
			data.CommitMs
		)
		if defineFastFlag2 then
			if data.LayoutEffectsMs > 0 then
				TelemetryService:LogStat(
					v9,
					{
						customFields = {
							rootName = rootName,
							deviceTier = deviceMemoryTier,
							updateType = "LayoutEffects",
							context = self.context,
						},
					},
					data.LayoutEffectsMs
				)
			end
			if defineFastFlag3 then
				TelemetryService:LogStat(
					v9,
					{
						customFields = {
							rootName = rootName,
							deviceTier = deviceMemoryTier,
							updateType = "DataModelUpdate",
							context = self.context,
						},
					},
					data.CommitMs - data.LayoutEffectsMs
				)
			end
		end
		rootsMetric.update_count += 1
		if data.RenderMs + data.CommitMs > rootsMetric.max_update_time_ms then
			rootsMetric.max_update_time_ms = data.RenderMs + data.CommitMs
		end
		rootsMetric.render_total_time_ms += data.RenderMs
		rootsMetric.commit_total_time_ms += data.CommitMs
		if data.RenderMs > rootsMetric.max_render_time_ms then
			rootsMetric.max_render_time_ms = data.RenderMs
		end
		if data.CommitMs > rootsMetric.max_commit_time_ms then
			rootsMetric.max_commit_time_ms = data.CommitMs
		end
		if defineFastFlag2 then
			if data.LayoutEffectsMs > 0 then
				rootsMetric.layout_effects_count += 1
				rootsMetric.layout_effects_total_time_ms += data.LayoutEffectsMs
				if data.LayoutEffectsMs > rootsMetric.max_layout_effects_time_ms then
					rootsMetric.max_layout_effects_time_ms = data.LayoutEffectsMs
				end
			end
			if defineFastFlag3 then
				rootsMetric.data_model_update_total_time_ms += data.CommitMs - data.LayoutEffectsMs
				if data.CommitMs - data.LayoutEffectsMs > rootsMetric.max_data_model_update_time_ms then
					rootsMetric.max_data_model_update_time_ms = data.CommitMs - data.LayoutEffectsMs
				end
			end
		end
	end
end

function class2:getFrameBucket(p: number): number
	p = math.max(0, p - 2)
	return math.min(4, math.floor(p / (50 / 3)) + 1)
end

function class2:processFrame(p: number)
	local frameMetrics = self.frameMetrics
	local reactFrameTimeMs = self.reactFrameTimeMs
	if scriptPlusExecutionTimeEnabled and defineFastFlag4 then
		local totalScriptPlusExecutionTime = RunService:GetTotalScriptPlusExecutionTime()
		if totalScriptPlusExecutionTime > 0 then
			frameMetrics.totalCorescriptTimeMs += totalScriptPlusExecutionTime
		end
	end

	frameMetrics.totalFrameCount += 1
	local frameBucket = self:getFrameBucket(p)
	frameMetrics.allFrameHistogram[frameBucket] += 1
	self.sessionMetrics.timePerFrame.sketch:insert(reactFrameTimeMs)
	if defineFastFlag then
		table.insert(self.sessionMetrics.timePerFrame.allData, reactFrameTimeMs)
	end

	if reactFrameTimeMs > 0 then
		frameMetrics.totalReactTimeMs += reactFrameTimeMs
		frameMetrics.reactFrameHistogram[frameBucket] += 1
		self.sessionMetrics.timePerReactFrame.sketch:insert(reactFrameTimeMs)
		if defineFastFlag then
			table.insert(self.sessionMetrics.timePerReactFrame.allData, reactFrameTimeMs)
		end

		frameMetrics.reactFrameCount += 1
		if reactFrameTimeMs > frameMetrics.maxReactFrameTimeMs then
			frameMetrics.maxReactFrameTimeMs = reactFrameTimeMs
		end

		local frameBucket2 = self:getFrameBucket(p - reactFrameTimeMs)
		local difference = frameBucket - frameBucket2
		frameMetrics.reactDropChangeHistogram[difference + 1] += 1
	end
end

function class2:reportPeriod()
	local frameMetrics = self.frameMetrics
	local period_length_ms = getCurrentTimeMs() - self.periodStartMs -- inferred equivalent call
	local customFields = {
		period_length_ms = period_length_ms,
		react_total_time_ms = frameMetrics.totalReactTimeMs,
		react_total_time_pct = frameMetrics.totalReactTimeMs / period_length_ms,
		react_frame_count = frameMetrics.reactFrameCount,
		total_frame_count = frameMetrics.totalFrameCount,
		corescript_total_time_ms = frameMetrics.totalCorescriptTimeMs,
		corescript_total_time_pct = frameMetrics.totalCorescriptTimeMs / period_length_ms,
		average_react_all_frame_ms = frameMetrics.totalReactTimeMs / frameMetrics.totalFrameCount,
		average_react_only_frame_ms =
			if frameMetrics.reactFrameCount > 0 then frameMetrics.totalReactTimeMs / frameMetrics.reactFrameCount else 0,

		max_react_frame_ms = frameMetrics.maxReactFrameTimeMs,
		all_frame_drop0 = frameMetrics.allFrameHistogram[1],
		all_frame_drop1 = frameMetrics.allFrameHistogram[2],
		all_frame_drop2 = frameMetrics.allFrameHistogram[3],
		all_frame_drop3 = frameMetrics.allFrameHistogram[4],
		react_frame_drop0 = frameMetrics.reactFrameHistogram[1],
		react_frame_drop1 = frameMetrics.reactFrameHistogram[2],
		react_frame_drop2 = frameMetrics.reactFrameHistogram[3],
		react_frame_drop3 = frameMetrics.reactFrameHistogram[4],
		react_drop_change0 = frameMetrics.reactDropChangeHistogram[1],
		react_drop_change1 = frameMetrics.reactDropChangeHistogram[2],
		react_drop_change2 = frameMetrics.reactDropChangeHistogram[3],
		react_drop_change3 = frameMetrics.reactDropChangeHistogram[4],
	}

	TelemetryService:LogEvent(v4, {
		standardizedFields = standardizedFields,
		customFields = customFields,
	})

	TelemetryService:LogStat(v5, {
		customFields = { stat = "ReactTotalTimePct", context = self.context, deviceTier = deviceMemoryTier },
	}, customFields.react_total_time_pct)

	if scriptPlusExecutionTimeEnabled and defineFastFlag4 then
		TelemetryService:LogStat(v5, {
			customFields = { stat = "TotalCorescriptTimePct", context = self.context, deviceTier = deviceMemoryTier },
		}, customFields.corescript_total_time_pct)
	end

	TelemetryService:LogStat(v5, {
		customFields = { stat = "AverageReactAllFrameMs", context = self.context, deviceTier = deviceMemoryTier },
	}, customFields.average_react_all_frame_ms)
	TelemetryService:LogStat(v5, {
		customFields = { stat = "AverageReactOnlyFrameMs", context = self.context, deviceTier = deviceMemoryTier },
	}, customFields.average_react_only_frame_ms)
	TelemetryService:LogStat(v5, {
		customFields = { stat = "MaxReactFrameMs", context = self.context, deviceTier = deviceMemoryTier },
	}, customFields.max_react_frame_ms)

	for i = 1, 4 do
		local bucket = i - 1
		TelemetryService:LogCounter(
			v6,
			{
				customFields = {
					category = "AllFrame",
					bucket = bucket,
					context = self.context,
					deviceTier = deviceMemoryTier,
				},
			},
			frameMetrics.allFrameHistogram[i]
		)
		TelemetryService:LogCounter(
			v6,
			{
				customFields = {
					category = "ReactFrame",
					bucket = bucket,
					context = self.context,
					deviceTier = deviceMemoryTier,
				},
			},
			frameMetrics.reactFrameHistogram[i]
		)
		TelemetryService:LogCounter(
			v6,
			{
				customFields = {
					category = "ReactDropChange",
					bucket = bucket,
					context = self.context,
					deviceTier = deviceMemoryTier,
				},
			},
			frameMetrics.reactDropChangeHistogram[i]
		)
	end

	for root_name, customFields2 in self.rootsMetrics do
		customFields2.root_name = root_name
		customFields2.update_total_time_ms = customFields2.render_total_time_ms + customFields2.commit_total_time_ms
		customFields2.total_time_ms = customFields2.update_total_time_ms + customFields2.passive_effects_total_time_ms
		customFields2.avg_render_time_ms = customFields2.render_total_time_ms / customFields2.update_count
		customFields2.context = self.context
		customFields2.total_time_pct = (
			customFields2.update_total_time_ms + customFields2.passive_effects_total_time_ms
		)
			/ customFields.react_total_time_ms
		customFields2.avg_update_time_ms = customFields2.update_total_time_ms / customFields2.update_count
		customFields2.avg_commit_time_ms = customFields2.commit_total_time_ms / customFields2.update_count
		if defineFastFlag2 then
			customFields2.avg_layout_effects_time_ms = customFields2.layout_effects_total_time_ms
				/ customFields2.layout_effects_count
			if defineFastFlag3 then
				customFields2.avg_data_model_update_time_ms = customFields2.data_model_update_total_time_ms
					/ customFields2.update_count
			end
		end
		customFields2.avg_passive_effects_time_ms = customFields2.passive_effects_total_time_ms
			/ customFields2.passive_effects_count
		customFields2.avg_time_to_update_ms = customFields2.total_time_to_update_ms / customFields2.update_count

		TelemetryService:LogEvent(v7, {
			standardizedFields = standardizedFields,
			customFields = customFields2,
		})

		TelemetryService:LogCounter(
			v8,
			{
				customFields = {
					rootName = customFields2.root_name,
					deviceTier = deviceMemoryTier,
					task = "RenderAndCommit",
					context = self.context,
				},
			},
			customFields2.update_count
		)
		if defineFastFlag2 then
			TelemetryService:LogCounter(
				v8,
				{
					customFields = {
						rootName = customFields2.root_name,
						deviceTier = deviceMemoryTier,
						task = "LayoutEffects",
						context = self.context,
					},
				},
				customFields2.layout_effects_count
			)
		end
		TelemetryService:LogCounter(
			v8,
			{
				customFields = {
					rootName = customFields2.root_name,
					deviceTier = deviceMemoryTier,
					task = "PassiveEffects",
					context = self.context,
				},
			},
			customFields2.passive_effects_count
		)
	end
end

function generatePercentilesFromSingleSketch(sketch)
	local text = "{"

	for i, part in parts do
		text ..= '"p' .. part .. '":'
		text ..= sketch:getPercentile(tonumber(part) or 0)
		if i < #parts then
			text ..= ","
		end
	end

	return text .. "}"
end

function generatePercentilesFromSketches(sketches, numRoots: number)
	local text = "{"

	for i, part in parts do
		text ..= '"p' .. part .. '":{'
		local v = tonumber(part) or 0
		local count = 0
		for k, sketch in sketches do
			count += 1
			text ..= '"' .. k .. '":' .. sketch:getPercentile(v)
			if count < numRoots then
				text ..= ","
			end
		end
		text ..= i < #parts and "}," or "}"
	end

	return text .. "}"
end

function class2:reportPercentError(list, sessionMetric, metric, rootName)
	table.sort(list)
	local numDatapoints = #list
	if numDatapoints < 1 then
		return
	end

	for _, percentile in parts do
		local item = list[math.ceil((tonumber(percentile) or 0) / 100 * numDatapoints)]

		local percentile2
		if sessionMetric.sketches then
			percentile2 = sessionMetric.sketches[rootName]:getPercentile(percentile)
		else
			percentile2 = sessionMetric.sketch:getPercentile(percentile)
		end

		local approxError = 0
		if item == 0 and percentile2 ~= 0 then
			continue
		end
		if item ~= 0 then
			approxError = (percentile2 - item) * 100 / item
		end

		local customFields = {
			rootName = rootName,
			percentile = percentile,
			metric = metric,
			numDatapoints = numDatapoints,
			context = self.context,
			approxError = approxError,
		}

		TelemetryService:LogEvent(v3, {
			standardizedFields = standardizedFields,
			customFields = customFields,
		})
	end
end

function class2:reportSession()
	if not self.started then
		return
	end

	local reactUpdateTime = generatePercentilesFromSketches(
		self.sessionMetrics.updateTime.sketches,
		self.sessionMetrics.updateTime.numRoots
	)
	local reactCommitTime = generatePercentilesFromSketches(
		self.sessionMetrics.commitTime.sketches,
		self.sessionMetrics.commitTime.numRoots
	)
	local reactTimeToUpdate = generatePercentilesFromSketches(
		self.sessionMetrics.timeToUpdate.sketches,
		self.sessionMetrics.timeToUpdate.numRoots
	)
	local timePerFrame = generatePercentilesFromSingleSketch(self.sessionMetrics.timePerFrame.sketch)
	local timePerReactFrame = generatePercentilesFromSingleSketch(self.sessionMetrics.timePerReactFrame.sketch)

	local customFields = {
		reactUpdateTime = reactUpdateTime,
		reactCommitTime = reactCommitTime,
		reactTimeToUpdate = reactTimeToUpdate,
		timePerFrame = timePerFrame,
		timePerReactFrame = timePerReactFrame,
	}
	if defineFastFlag then
		for k, sessionMetric in self.sessionMetrics do
			if sessionMetric.sketches then
				for k2, list in sessionMetric.allData do
					self:reportPercentError(list, sessionMetric, k, k2)
				end
			else
				self:reportPercentError(sessionMetric.allData, sessionMetric, k, "all")
			end
		end
	end

	TelemetryService:LogEvent(v2, {
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end

local object = class2.new(FStringReactSchedulingContext)
return object