local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local Constants = require(Package.Common.Constants)
local React = dependencies.React
local DiscoverabilityModalAnalyticsContext = require(Package.Analytics.DiscoverabilityModalAnalyticsContext)
local setupFireAnalyticsEvents = require(Package.Analytics.setupFireAnalyticsEvents)
local AnalyticsService = require(Package.Analytics.AnalyticsService)

local useSelector = dependencies.Hooks.useSelector

local function Container(p)
	return function(props)
		local uid = useSelector(function(p)
			return p.LocalUserId
		end)

		return React.createElement(DiscoverabilityModalAnalyticsContext.Provider, {
			value = {
				fireAnalyticsEvent = setupFireAnalyticsEvents({
					analytics = AnalyticsService,
					defaultAnalyticsInfo = {
						uid = uid,
						entry = if props.navigation
							then props.navigation.getParam(Constants.ENTRY_POINT)
							else props.entryPoint,
					},
				}),
			},
		}, { React.createElement(p, props) })
	end
end

return Container