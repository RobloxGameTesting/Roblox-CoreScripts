local parent = script.Parent.Parent
local parent2 = parent.Parent

local TelemetryService = require(parent2.MockableProxyServices).TelemetryService
local Placement = require(parent.Enum.Placement)
local DeviceTier = require(parent2.Devices).DeviceTier

local defineFastFlag = game:DefineFastFlag("AppNavDeviceTier", false)
local FFlagAppNavTelemetryLogger = require(parent2.SharedFlags).FFlagAppNavTelemetryLogger

local result
if FFlagAppNavTelemetryLogger then
	result = require(parent2.Loggers).Logger:new("AppNavTelemetry")
end

local standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo, Enum.TelemetryStandardizedField.AddSessionInfo }

local deviceMemoryTier = if defineFastFlag then DeviceTier.GetDeviceMemoryTier() else nil

local v = {
	eventName = "AppNav_SwitchTab",
	backends = { "RobloxTelemetryStat" },
	throttlingPercentage = 10000,
	lastUpdated = { 2026, 3, 12 },
	description = "App Nav switch tab",
	links = "https://roblox.atlassian.net/wiki/x/1ACaAQE",
}

local v2 = {
	eventName = "AppNav_SwitchTab",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = { 2026, 3, 12 },
	description = "App Nav switch tab",
	links = "https://roblox.atlassian.net/wiki/x/1ACaAQE",
}

local v3 = {
	eventName = "AppNav_IsVisibleChanged",
	backends = { "RobloxTelemetryStat" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 3, 17 },
	description = "App Nav isVisible prop changed",
	links = "https://roblox.atlassian.net/wiki/x/1ACaAQE",
}

local v4 = {
	eventName = "AppNav_IsVisibleChanged",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 3, 17 },
	description = "App Nav isVisible prop changed",
	links = "https://roblox.atlassian.net/wiki/x/1ACaAQE",
}

local v5 = {
	eventName = "AppNav_PlacementChanged",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 3, 17 },
	description = "App Nav placement prop changed",
	links = "https://roblox.atlassian.net/wiki/x/1ACaAQE",
}

local v6

local function logSwitchTabStart(previousPage: string, nextPage: string)
	v6 = {
		previousPage = previousPage,
		nextPage = nextPage,
		startTime = os.clock(),
	}
end

local function reportSwitchTab(previous_page: string, current_page: string, duration: number)
	TelemetryService:LogStat(v, {
		customFields = {
			previous_page = previous_page,
			current_page = current_page,
			device_tier = if defineFastFlag then deviceMemoryTier else nil,
		},
	}, duration)
	TelemetryService:LogEvent(v2, {
		customFields = {
			previous_page = previous_page,
			current_page = current_page,
			duration = duration,
		},
		standardizedFields = standardizedFields,
	})
	if FFlagAppNavTelemetryLogger then
		result:info(
			"AppNav switch_tab previous={} current={} duration_ms={} device_tier={}",
			tostring(previous_page),
			tostring(current_page),
			string.format("%.2f", duration),
			tostring(deviceMemoryTier)
		)
	end
end

local function logSwitchTabEnd(nextPage: string)
	if not v6 then
		return
	end
	if nextPage ~= v6.nextPage then
		v6 = nil
		return
	end

	local previousPage = v6.previousPage
	local duration = (os.clock() - v6.startTime) * 1000
	v6 = nil
	reportSwitchTab(previousPage, nextPage, duration)
end

local v7

local function logVisibilityStart(nextValue: boolean)
	v7 = {
		nextValue = nextValue,
		startTime = os.clock(),
	}
end

local function reportVisibility(is_visible: boolean, duration: number)
	TelemetryService:LogStat(v3, {
		customFields = {
			is_visible = is_visible,
			device_tier = if defineFastFlag then deviceMemoryTier else nil,
		},
	}, duration)
	TelemetryService:LogEvent(v4, {
		customFields = {
			is_visible = is_visible,
			duration = duration,
		},
		standardizedFields = standardizedFields,
	})
	if FFlagAppNavTelemetryLogger then
		result:info(
			"AppNav is_visible_changed is_visible={} duration_ms={} device_tier={}",
			tostring(is_visible),
			string.format("%.2f", duration),
			tostring(deviceMemoryTier)
		)
	end
end

local function logVisibilityEnd(nextValue: boolean)
	if not v7 then
		return
	end
	if nextValue ~= v7.nextValue then
		v7 = nil
		return
	end

	local duration = (os.clock() - v7.startTime) * 1000
	v7 = nil
	reportVisibility(nextValue, duration)
end

local previous_placement

local function logPlacement(current_placement)
	if current_placement == previous_placement then
		return
	end
	TelemetryService:LogCounter(v5, {
		customFields = {
			previous_placement = previous_placement,
			current_placement = current_placement,
		},
	})
	if FFlagAppNavTelemetryLogger then
		result:info(
			"AppNav placement_changed previous={} current={}",
			tostring(previous_placement),
			tostring(current_placement)
		)
	end
	previous_placement = current_placement
end

local function reset()
	v6 = nil
	v7 = nil
	previous_placement = nil
end

return {
	logSwitchTabStart = logSwitchTabStart,
	logSwitchTabEnd = logSwitchTabEnd,
	logVisibilityStart = logVisibilityStart,
	logVisibilityEnd = logVisibilityEnd,
	logPlacement = logPlacement,
	reset = reset,
}