local parent = script.Parent.Parent
local parent2 = parent.Parent

local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Analytics = require(parent2.Analytics)

local analytics = Analytics.Analytics.new(RbxAnalyticsService)
local getPlatformTarget = Analytics.getPlatformTarget

local function setRBXEventStream(_, p: string, value: string, options)
	options = options or {}
	EventIngestService:SetRBXEventStream(getPlatformTarget(), p, value, options)
end

local function sendEventDeferred(_, p: string, p2: string, options)
	options = options or {}
	EventIngestService:SendEventDeferred(getPlatformTarget(), p, p2, options)
end

return {
	Diag = analytics.Diag,
	EventStream = {
		setRBXEventStream = setRBXEventStream,
		sendEventDeferred = sendEventDeferred,
	},
}