local parent = script.Parent.Parent
local parent2 = parent.Parent

local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Analytics = require(parent2.Analytics)
local LoggingProtocol = require(parent2.LoggingProtocol)

local analytics = Analytics.Analytics.new(RbxAnalyticsService)
local getPlatformTarget = Analytics.getPlatformTarget

local function setRBXEventStream(_, p: string, value: string, options)
	options = options or {}
	EventIngestService:SetRBXEventStream(getPlatformTarget(), p, value, options)
end

return {
	Diag = analytics.Diag,
	EventStream = { setRBXEventStream = setRBXEventStream },
	Telemetry = LoggingProtocol.default,
}