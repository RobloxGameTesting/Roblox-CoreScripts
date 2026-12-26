local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local EditProfileIXP = require(EditProfile.Flags.EditProfileIXP)

local Analytics = require(EditProfile.Analytics)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService

local EditUsernameWrapper = require(script.Parent.EditUsernameWrapper)

local function EditUsernameAnalyticsWrapper(props)
	local uid = useLocalUserId()

	local isExperimentEnabled = EditProfileIXP.useIsExperimentEnabled()

	if isExperimentEnabled then
		return React.createElement(Analytics.Context.Provider, {
			value = {
				fireAnalyticsEvent = Analytics.setupFireAnalyticsEvents({
					analytics = DefaultAnalyticsService,
					infoForAllEvents = { uid = uid },
				}),
			},
		}, { React.createElement(EditUsernameWrapper, props) })
	end
	return React.createElement(EditUsernameWrapper, props)
end

return EditUsernameAnalyticsWrapper