local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local IntervalPerformanceTracker = script:FindFirstAncestor("IntervalPerformanceTracker")
local parent = IntervalPerformanceTracker.Parent
local Analytics = require(parent.Analytics).Analytics
local analytics = Analytics.new(RbxAnalyticsService)
local Dash = require(parent.Dash)
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default
local AppCommonLib = require(parent.AppCommonLib)

local isSpatial = AppCommonLib.isSpatial

local function getDefaultMetadata(metaData)
	local platform = UserInputService:GetPlatform()
	if isSpatial() then
		platform = "VR"
	end
	local defaultMetadata = {
		appVersion = RunService:GetRobloxVersion(),
		userAgent = HttpService:GetUserAgent(),
		coreScriptVersion = RunService:GetCoreScriptVersion(),
		platform = platform,
	}

	defaultMetadata = Dash.assign(defaultMetadata, metaData)

	return defaultMetadata
end

local function sendFPSStat(data)
	local excludeEventStream = data.excludeEventStream ~= false
	local defaultMetadata = getDefaultMetadata(data.metaData)

	if not data.excludeStat then
		local v = {
			eventName = data.statName,
			backends = { "RobloxTelemetryStat" },
			lastUpdated = { 2025, 4, 28 },
			description = "Stat to track FPS metrics.",
			links = "",
		}
		default:logRobloxTelemetryStat(v, data.interval, defaultMetadata)
	end

	if not excludeEventStream and data.eventStreamName then
		analytics.EventStream:sendEventDeferred(data.eventStreamName, "robloxFPSMetrics", defaultMetadata)
	end
end

return sendFPSStat