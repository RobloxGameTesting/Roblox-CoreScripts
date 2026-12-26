local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local Analytics = require(parent.Analytics).Analytics
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local RoactChatAnalytics = require(script.Parent.RoactChatAnalytics)

local AnalyticsContext = require(AppChat.LegacyAnalytics.AnalyticsContext)

return function(p)
	local analytics = Analytics.new(RbxAnalyticsService)

	return Roact.createElement(
		AnalyticsContext.Provider,
		{
			value = RoactChatAnalytics.new(analytics, p.localUserId),
		},
		Roact.oneChild(p[Roact.Children])
	)
end