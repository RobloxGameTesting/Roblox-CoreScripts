local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")
local TelemetryService = game:GetService("TelemetryService")

local LoggingProtocol = require(CorePackages.Workspace.Packages.LoggingProtocol)

local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")

local throttlingPercentage = game:DefineFastInt("OpenReactPageThrottleHundredthsPercent", 0)
local throttlingPercentage2 = game:DefineFastInt("CloseReactPageThrottleHundredthsPercent", 0)

local ReactPageAnalytics = {}
ReactPageAnalytics.__index = ReactPageAnalytics

ReactPageAnalytics.configs = {
	openPage = {
		eventName = "ingame_menu_action",
		backends = { LoggingProtocol.TelemetryBackends.EventIngest },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 2025, 9, 23 },
		description = "Fires when a React menu page is opened",
	},
	closePage = {
		eventName = "ingame_menu_action",
		backends = { LoggingProtocol.TelemetryBackends.EventIngest },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 2025, 9, 23 },
		description = "Fires when a React menu page is closed",
	},
}

function ReactPageAnalytics.new()
	local self = {}
	return setmetatable(self, ReactPageAnalytics)
end

function ReactPageAnalytics:_logEventWithStandardizedFields(page, eventContext: string, options)
	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}
	local customFields = options or {}

	if telemetryServicePlaySessionInfoEnabled then
		table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddPlaySessionId)
	else
		customFields.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	TelemetryService:LogEvent(page, {
		eventContext = eventContext,
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end

function ReactPageAnalytics:openPage(p: string)
	local text = `open_{p}_page`
	self:_logEventWithStandardizedFields(self.configs.openPage, text)
end

function ReactPageAnalytics:closePage(p: string)
	local text = `close_{p}_page`
	self:_logEventWithStandardizedFields(self.configs.closePage, text)
end

return ReactPageAnalytics