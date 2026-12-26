local DiscoverabilityModal = script:FindFirstAncestor("DiscoverabilityModal")
local parent = DiscoverabilityModal.Parent
local EventIngestService = game:GetService("EventIngestService")

local analytics = require(parent.Analytics).Analytics.new(game:GetService("RbxAnalyticsService"))
local setupSetRbxEventStream = require(script.Parent.setupSetRbxEventStream)

return {
	EventStream = { setRBXEventStream = setupSetRbxEventStream(EventIngestService) },
	Diag = analytics.Diag,
}