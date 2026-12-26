local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Dash = require(parent.Dash)
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default

local AnalyticsService = require(script.Parent.AnalyticsService)
local isSpatial = require(parent.AppCommonLib).isSpatial

local function getAXStatMetadata(items)
	local platform = UserInputService:GetPlatform()

	if isSpatial() then
		platform = "VR"
	end
	local v = {
		AppVersion = RunService:GetRobloxVersion(),
		UserAgent = HttpService:GetUserAgent(),
		CoreScriptVersion = RunService:GetCoreScriptVersion(),
		Platform = platform,
	}

	if items and next(items) ~= nil then
		v = Dash.assign({}, v, items)
	end

	return v
end

local function sendAXStat(data)
	if not data.excludeStat then
		local v = {
			eventName = data.statName,
			backends = { "RobloxTelemetryStat" },
			lastUpdated = { 2024, 11, 19 },
			description = "Stat to track Avatar Experience latency.",
			links = "",
		}
		local result = getAXStatMetadata(data.metaData)
		default:logRobloxTelemetryStat(v, data.deltaMs, result)
	end

	if not data.excludeTelemetry then
		local state = {
			deltaMs = data.deltaMs,
			metricName = data.statName,
		}
		if data.metaData then
			state.coldStart = data.metaData.ColdStart
			state.category = data.metaData.Category
			state.subcategory = data.metaData.Subcategory
			state.page = data.metaData.Page
			state.opaquePage = data.metaData.OpaquePage
		end

		local result = getAXStatMetadata()
		state.appVersion = result.AppVersion
		state.userAgent = result.UserAgent
		state.coreScriptVersion = result.CoreScriptVersion
		state.platform = result.Platform

		local customEventStreamSchemaName
		if data.customEventStreamSchemaName then
			customEventStreamSchemaName = data.customEventStreamSchemaName
		else
			customEventStreamSchemaName = "marketplacePerformanceMetric"
		end

		AnalyticsService.EventStream:sendEventDeferred(data.statName, customEventStreamSchemaName, state)
	end
end

return sendAXStat