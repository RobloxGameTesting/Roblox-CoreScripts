local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local React = dependencies.React
local FriendsCarouselAnalyticsContext = require(script.Parent.FriendsCarouselAnalyticsContext)

local function useAnalytics()
	return React.useContext(FriendsCarouselAnalyticsContext)
end

return useAnalytics