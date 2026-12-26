local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent

local Dash = require(parent.Dash)
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default
local AppCommonLib = require(parent.AppCommonLib)
local TelemetryService = require(parent.TelemetryService)
local EventStreamReporter = TelemetryService.EventStreamReporter
local eventStreamReporter = EventStreamReporter.new(default)

local isSpatial = AppCommonLib.isSpatial
local ttiDebugLog = require(script.Parent.ttiDebugLog)
local Util = require(script.Parent.Util)
local FFlagTTITrackerMemoryTracking = require(script.Parent.FFlagTTITrackerMemoryTracking)
local FFlagTTIEventStreamPlaySessionContext = require(parent.SharedFlags).FFlagTTIEventStreamPlaySessionContext
local FFlagLuaAppEdpPrefetch = require(parent.SharedFlags).FFlagLuaAppEdpPrefetch
local types = require(script.Parent.Parent.Stores.types)

local defineFastString = game:DefineFastString("TTIMetricsTableName", "marketplacePerformanceMetric")

local defineFastFlag = game:DefineFastFlag("AXTTIAddNumElementsRendered", false)

local defineFastFlag2 = game:DefineFastFlag("TTIEmitPointsEvent", false)

local v = {
	eventName = "ua_page_load_time",
	backends = { LoggingProtocol.TelemetryBackends.Points },
	lastUpdated = { 2026, 9, 3 },
	description = "Raw per-page-load TTI event to Elasticsearch (Points) for exact-percentile PLT dashboards.",
	links = "",
}

game:DefineFastInt("TimeToInteractiveTrackerSampleRate", 0)

game:DefineFastInt("TTIPointsEventSampleRate", 0)

local function getDefaultMetadata(path)
	local platform = tostring(UserInputService:GetPlatform())
	if isSpatial() then
		platform = "VR"
	end

	local v = {
		AppVersion = RunService:GetRobloxVersion(),
		UserAgent = HttpService:GetUserAgent(),
		CoreScriptVersion = RunService:GetCoreScriptVersion(),
		Platform = platform,
	}

	return Dash.assign(v, path)
end

local function sendTTIStat(data)
	local clamped = math.clamp(
		if data.samplingRateOverride ~= nil then data.samplingRateOverride else game:GetFastInt("TimeToInteractiveTrackerSampleRate"),
		0,
		1000
	)

	local randomValue = math.random(1, 1000)

	if clamped < randomValue and not RunService:IsStudio() then
		return
	end

	local v2 = {
		eventName = data.statName,
		backends = { "RobloxTelemetryStat" },
		lastUpdated = { 2026, 1, 14 },
		description = "Stat to track Time-To-Interactive (TTI) latency metrics.",
		links = "",
	}

	local defaultMetadata = getDefaultMetadata(data.metaData)

	local function logMemoryStats(name: string, totalMemoryMB: number?, luaHeapMB: number?)
		if totalMemoryMB then
			local clone = table.clone(v2)
			clone.eventName = name .. "_TotalMemoryMB"
			default:logRobloxTelemetryStat(clone, totalMemoryMB, defaultMetadata)
		end
		if luaHeapMB then
			local clone = table.clone(v2)
			clone.eventName = name .. "_LuaHeapMB"
			default:logRobloxTelemetryStat(clone, luaHeapMB, defaultMetadata)
		end
	end

	default:logRobloxTelemetryStat(v2, data.deltaMs, defaultMetadata)

	if data.milestones then
		local milestoneStats = Util.generateMilestoneStats(data.statName, data.milestones)
		for _, milestoneStat in milestoneStats do
			local clone = table.clone(v2)
			clone.eventName = milestoneStat.eventName
			default:logRobloxTelemetryStat(clone, milestoneStat.deltaMs, defaultMetadata)
			if FFlagTTITrackerMemoryTracking then
				logMemoryStats(milestoneStat.eventName, milestoneStat.totalMemoryMB, milestoneStat.luaHeapMB)
			end
		end
	end

	if FFlagTTITrackerMemoryTracking then
		logMemoryStats(data.statName, data.totalMemoryMB, data.luaHeapMB)
	end

	local state = {
		deltaMs = data.deltaMs,
		metricName = data.statName,
	}

	if data.metaData then
		state.coldStart = data.metaData.coldStart
		state.category = data.metaData.category
		state.subcategory = data.metaData.subcategory
		state.page = data.metaData.page
		state.opaquePage = data.metaData.opaquePage
		if FFlagLuaAppEdpPrefetch then
			state.prefetch = data.metaData.prefetch
		end
		if defineFastFlag then
			state.num_elements_rendered = data.metaData.numElementsRendered
		end
	end

	local defaultMetadata2 = getDefaultMetadata({})
	state.appVersion = defaultMetadata2.AppVersion
	state.userAgent = defaultMetadata2.UserAgent
	state.coreScriptVersion = defaultMetadata2.CoreScriptVersion
	state.platform = defaultMetadata2.Platform

	state.total_memory_mb = data.totalMemoryMB
	state.lua_heap_mb = data.luaHeapMB

	if data.milestones then
		local value = Util.milestonesToProto(data.milestones)
		local success, result = pcall(function()
			return HttpService:JSONEncode(value)
		end)
		if success then
			state.milestones_json = result
		end
	end

	local currentState = state
	if FFlagTTIEventStreamPlaySessionContext and (data.playSessionId or data.universeId) then
		currentState = table.clone(state)
		currentState.play_session_id = data.playSessionId
		currentState.universe_id = data.universeId
	end
	eventStreamReporter:sendTelemetryEvent(defineFastString, defineFastString, currentState)

	if
		defineFastFlag2
		and (
			math.clamp(game:GetFastInt("TTIPointsEventSampleRate"), 0, 1000) >= math.random(1, 1000)
			or RunService:IsStudio()
		)
	then
		local clone = table.clone(state)
		clone.milestones_json = nil
		if data.milestones then
			for k, v3 in Util.milestonesToPointsFields(data.milestones) do
				clone[k] = v3
			end
		end

		default:logRobloxTelemetryEvent(v, nil, clone)
	end

	ttiDebugLog("sendTTIStat", data.statName, data.deltaMs, state, data.milestones)
end

return sendTTIStat