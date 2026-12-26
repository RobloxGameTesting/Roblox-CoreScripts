local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local EventIngestService = game:GetService("EventIngestService")

local analytics = require(parent.Analytics).Analytics.new(game:GetService("RbxAnalyticsService"))
local setupSetRbxEventStream = require(script.Parent.setupSetRbxEventStream)

return {
	EventStream = { setRBXEventStream = setupSetRbxEventStream(EventIngestService) },
	Diag = analytics.Diag,
}