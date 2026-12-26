local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Analytics = require(parent.Analytics)
local analytics = Analytics.Analytics.new(RbxAnalyticsService)
local getPlatformTarget = Analytics.getPlatformTarget

local function setRBXEventStream(_, p: string, value: string, options)
	options = options or {}
	EventIngestService:SetRBXEventStream(getPlatformTarget(), p, value, options)
end

return {
	Diag = analytics.Diag,
	EventStream = { setRBXEventStream = setRBXEventStream },
}