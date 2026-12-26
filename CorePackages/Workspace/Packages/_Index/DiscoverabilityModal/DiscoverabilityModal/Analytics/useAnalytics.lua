local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local React = dependencies.React
local DiscoverabilityModalAnalyticsContext = require(script.Parent.DiscoverabilityModalAnalyticsContext)

local function useAnalytics()
	return React.useContext(DiscoverabilityModalAnalyticsContext)
end

return useAnalytics