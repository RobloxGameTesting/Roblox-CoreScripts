local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local AnalyticsContext = require(script.Parent.AnalyticsContext)

local function useAnalytics()
	return React.useContext(AnalyticsContext)
end

return useAnalytics