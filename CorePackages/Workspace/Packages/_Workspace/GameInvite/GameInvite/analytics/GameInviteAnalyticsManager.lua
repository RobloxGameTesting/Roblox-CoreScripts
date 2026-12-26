local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local GameInvite = script:FindFirstAncestor("GameInvite")
local GameInviteAnalytics = require(GameInvite.analytics.GameInviteAnalytics)
local parent = GameInvite.Parent

local eventStream = require(parent.Analytics).AnalyticsReporters.EventStream
local diag = require(parent.Analytics).AnalyticsReporters.Diag

local result = GameInviteAnalytics.new()
	:withEventStream(eventStream.new(RbxAnalyticsService))
	:withDiag(diag.new(RbxAnalyticsService))

return result