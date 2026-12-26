local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local IntervalPerformanceTracker = script:FindFirstAncestor("IntervalPerformanceTracker")
local parent = IntervalPerformanceTracker.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default
local AppCommonLib = require(parent.AppCommonLib)
local isSpatial = AppCommonLib.isSpatial
local DeviceTier = require(parent.Devices).DeviceTier

local FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels = require(parent.SharedFlags).FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels

local JANKY_FRAME_BANDS = require(script.Parent.ScrollFrameBands).JANKY_FRAME_BANDS

local v = {
	eventName = "luaScrollFrameBucket",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 9, 1 },
	description = FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels
		and "Per-frame-time-band frame counts for scroll perf; one increment per band per scroll session. Carries length_band and velocity_band labels when available."
		or "Per-frame-time-band frame counts for scroll perf; one increment per band per scroll session.",
	links = "",
}

local v2 = {
	eventName = "luaScrollSession",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 9, 1 },
	description = FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels
		and "Completed scroll-session count for scroll perf; one increment per session. Carries a jank_band label (per-session % of frames >= 18 ms, bucketed) so sum by jank_band is the session count and the per-band split reproduces the rollup's sessions_jank_* histogram. Also carries length_band (seconds) and velocity_band (screens per second) when available."
		or "Completed scroll-session count for scroll perf; one increment per session. Carries a jank_band label (per-session % of frames >= 18 ms, bucketed) so sum by jank_band is the session count and the per-band split reproduces the rollup's sessions_jank_* histogram.",
	links = "",
}

local function bandFor(p: number, items, list) -- 2 equivalent calls inferred from this helper
	for k, item in items do
		if item > p then
			return list[k]
		end
	end
	return list[#list]
end

local list = { 2, 4, 6, 8, 10, 15, 20, 25, 30, 40, 50, 60, 80 }
local list2 = {
	"0_2",
	"2_4",
	"4_6",
	"6_8",
	"8_10",
	"10_15",
	"15_20",
	"20_25",
	"25_30",
	"30_40",
	"40_50",
	"50_60",
	"60_80",
	"80_100",
}
local function jankBandForRate(x: number) -- 1 equivalent call inferred from this helper
	for k, item in list do
		if item > x then
			return list2[k]
		end
	end
	return list2[#list2]
end

local items = { 1.5, 3 }
local list3 = { "0_to_1_5s", "1_5s_to_3s", "3s_plus" }
local items2 = { 0.75, 1.5 }
local list4 = { "0_to_0_75", "0_75_to_1_5", "1_5_plus" }

local deviceMemoryTier
local function getMemTier() -- 1 equivalent call inferred from this helper
	if deviceMemoryTier == nil then
		deviceMemoryTier = DeviceTier.GetDeviceMemoryTier()
	end
	return deviceMemoryTier or "unknown"
end

local function getPlatform() -- 1 equivalent call inferred from this helper
	if isSpatial() then
		return "VR"
	end
	local success, result = pcall(function()
		return UserInputService:GetPlatform()
	end)
	if success and result then
		return result.Name
	end
	return nil
end

local function sendScrollFrameCounters(data)
	local success, result = pcall(function()
		return HttpService:JSONDecode(data.frameBucketsJson)
	end)
	if not success or typeof(result) ~= "table" then
		return
	end

	local state = {
		intervalName = data.intervalName,
		mem_tier = getMemTier(), -- inferred equivalent call
	}
	local platform = getPlatform() -- inferred equivalent call
	if platform then
		state.platform = platform
	end
	if data.scrollType then
		state.scroll_type = data.scrollType
	end

	local scrollSeconds
	if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels then
		scrollSeconds = data.scrollSeconds
	end

	if scrollSeconds then
		local v3
		if scrollSeconds > 0 and data.distanceScreens then
			v3 = data.distanceScreens / scrollSeconds
		end

		if scrollSeconds <= 0 or v3 and v3 > 20 then
			state.length_band = "unknown"
			state.velocity_band = "unknown"
		else
			state.length_band = bandFor(scrollSeconds, items, list3) -- inferred equivalent call
			state.velocity_band = if v3 then bandFor(v3, items2, list4) else "unknown" -- inferred equivalent call
		end
	end

	local sum = 0
	local sum2 = 0
	for bucket, value in result do
		if typeof(value) == "number" and value > 0 then
			sum += value
			if JANKY_FRAME_BANDS[bucket] then
				sum2 += value
			end
			local clone = table.clone(state)
			clone.bucket = bucket
			default:logRobloxTelemetryCounter(v, value, clone)
		end
	end

	if sum == 0 then
		return
	end

	local v3 = sum2 / sum * 100
	local clone = table.clone(state)
	clone.jank_band = jankBandForRate(v3) -- inferred equivalent call
	default:logRobloxTelemetryCounter(v2, 1, clone)
end

return sendScrollFrameCounters