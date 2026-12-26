local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local EditProfileBackground = require(parent.EditProfileBackground)
local refreshProfilePlatformUserInfo = require(ProfilePlatform.Networking.refreshProfilePlatformUserInfo)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local Enums = require(ProfilePlatform.Common.Enums)

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService
local Analytics = require(parent.EditProfileBackground).Analytics

local function EditProfileBackgroundPageWrapper(_)
	local dispatch = useDispatch()
	local uid = useLocalUserId()

	local profileBackgroundData = useProfileJsonComponent(Enums.Components.ProfileBackground)

	local onBackgroundChanged = React.useCallback(function()
		dispatch(refreshProfilePlatformUserInfo(tostring(uid)))
	end)

	local fireAnalyticsEvent = Analytics.setupFireAnalyticsEvents({
		analytics = {
			EventStream = DefaultAnalyticsService.EventStream,
			Telemetry = DefaultAnalyticsService.Telemetry,
		},
		infoForAllEvents = { uid = tostring(uid) },
	})

	return React.createElement(Analytics.Context.Provider, {
		value = { fireAnalyticsEvent = fireAnalyticsEvent },
	}, {
		React.createElement(EditProfileBackground.EditProfileBackgroundPage, {
			onBackgroundChanged = onBackgroundChanged,
			profileBackgroundData = profileBackgroundData,
		}),
	})
end

return EditProfileBackgroundPageWrapper