local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local React = dependencies.React
local PYMKCarouselAnalyticsContext = require(script.Parent.PYMKCarouselAnalyticsContext)

local function useAnalytics()
	return React.useContext(PYMKCarouselAnalyticsContext)
end

return useAnalytics