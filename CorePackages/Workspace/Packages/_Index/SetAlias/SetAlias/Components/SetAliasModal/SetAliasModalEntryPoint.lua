local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local dependencies = require(Package.dependencies)
local React = dependencies.React
local useLocalUserId = dependencies.Hooks.useLocalUserId

local Analytics = require(Package.Analytics)
local Constants = require(Package.Common.Constants)
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService

local SetAliasModalContainer = require(script.Parent.SetAliasModalContainer)

local function SetAliasModalEntryPoint(props)
	local uid = useLocalUserId()

	return React.createElement(Analytics.Context.Provider, {
		value = {
			fireAnalyticsEvent = Analytics.setupFireAnalyticsEvents({
				analytics = DefaultAnalyticsService,
				infoForAllEvents = {
					uid = uid,
					origin = props.navigation.getParam(Constants.ORIGIN),
				},
			}),
		},
	}, { React.createElement(SetAliasModalContainer, props) })
end

return SetAliasModalEntryPoint