local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local SessionService = game:GetService("SessionService")
local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")

local parent = AvatarExperienceAnalytics.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default
local Analytics = require(parent.Analytics)
local analytics = Analytics.Analytics.new(RbxAnalyticsService)
local getPlatformTarget = Analytics.getPlatformTarget

local defineFastFlag = game:DefineFastFlag("AXSendSessionForEvents", false)

local function setRBXEventStream(_, p: string, value: string, options)
	options = options or {}
	EventIngestService:SetRBXEventStream(getPlatformTarget(), p, value, options)
end

local function sendEventDeferred(_, p: string, p2: string, options)
	options = options or {}
	EventIngestService:SendEventDeferred(getPlatformTarget(), p, p2, options)
end

local function sendEventImmediately(_, p: string, p2: string, options)
	options = options or {}
	EventIngestService:SendEventImmediately(getPlatformTarget(), p, p2, options)
end

local function sendTelemetryEvent(_, p: string, p2: string, p3)
	local v = {
		eventName = p2,
		backends = { default.TelemetryBackends.EventIngest },
		throttlingPercentage = 10000,
	}
	default:logRobloxTelemetryEvent(
		v,
		{ Enum.TelemetryStandardizedField.AddSessionInfo },
		p3,
		p
	)

	if defineFastFlag then
		default:logRobloxTelemetryEvent({
			eventName = "sessionIdDebugEvent",
			backends = { default.TelemetryBackends.EventIngest },
			throttlingPercentage = 10000,
		}, { Enum.TelemetryStandardizedField.AddSessionInfo }, {
			testEventName = p2,
			sessionTagL2a = SessionService:GetSessionTag("level2a"),
		}, p)
	end
end

return {
	Diag = analytics.Diag,
	EventStream = {
		setRBXEventStream = setRBXEventStream,
		sendEventDeferred = sendEventDeferred,
		sendEventImmediately = sendEventImmediately,
		sendTelemetryEvent = sendTelemetryEvent,
	},
}