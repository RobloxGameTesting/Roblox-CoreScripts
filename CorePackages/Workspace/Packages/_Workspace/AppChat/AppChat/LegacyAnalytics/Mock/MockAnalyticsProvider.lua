local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local Analytics = require(parent.Analytics).Analytics
local RoactChatAnalytics = require(script.Parent.Parent.RoactChatAnalytics)
local AnalyticsContext = require(script.Parent.Parent.AnalyticsContext)

return function(byChildren)
	local mock = Analytics.mock()

	local randomValue = tostring(math.random(999999999))

	return Roact.createElement(
		AnalyticsContext.Provider,
		{
			value = RoactChatAnalytics.new(mock, randomValue),
		},
		Roact.oneChild(byChildren[Roact.Children])
	)
end