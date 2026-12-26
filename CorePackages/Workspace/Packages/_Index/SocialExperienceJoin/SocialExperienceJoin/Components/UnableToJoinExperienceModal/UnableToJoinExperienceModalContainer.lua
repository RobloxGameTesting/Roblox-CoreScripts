local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent

local React = require(parent.React)
local Navigation = require(parent.Navigation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UserProfiles = require(parent.UserProfiles)
local RobloxAppNavigation = require(parent.RobloxAppNavigation)

local initializeSocialExperienceJoinAnalytics = require(SocialExperienceJoin.Analytics.initializeSocialExperienceJoinAnalytics)
local EventNames = require(SocialExperienceJoin.Analytics.EventNames)

local useNavigation = Navigation.useNavigation
local useNavigationProps = RobloxAppNavigation.useNavigationProps
local useScreenSize = RobloxAppHooks.useScreenSize

local UnableToJoinExperienceModal = require(script.Parent.UnableToJoinExperienceModal)

local function UnableToJoinExperienceModalContainer(p)
	local navigation = useNavigation()
	local navigationProps = useNavigationProps(function(universeId, data)
		return {
			universeId = universeId,
			userId = data.userId,
			openGameDetailsPeekViewClosed = data.openGameDetailsPeekViewClosed,
			analyticProps = data.analyticProps,
		}
	end)

	local result = React.useMemo(function()
		return initializeSocialExperienceJoinAnalytics(navigationProps.analyticProps)
	end, { navigationProps.analyticProps })

	local screenSize = useScreenSize()
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { navigationProps.userId },
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})
	local combinedName
	if userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, navigationProps.userId)
	else
		combinedName = ""
	end

	local callback = React.useCallback(function()
		navigation.pop()
	end, { navigation })

	local cancel = React.useCallback(function()
		result.fireAnalyticsEvent(EventNames.UnableToJoinCancel, {
			universeId = navigationProps.universeId,
			profileUserId = navigationProps.userId,
		})

		callback()
	end, { callback })

	local openGameDetailsPeekView = React.useCallback(
		function()
			result.fireAnalyticsEvent(EventNames.UnableToJoinViewDetails, {
				universeId = navigationProps.universeId,
				profileUserId = navigationProps.userId,
			})

			callback()

			p.openGameDetailsPeekView(navigationProps.universeId, {
				mountAsFullView = true,
				showBackButton = true,
				onPeekViewClosed = navigationProps.openGameDetailsPeekViewClosed,
			})
		end,
		{
			navigation,
			navigationProps.universeId,
			navigationProps.userId,
			navigationProps.openGameDetailsPeekViewClosed,
			p.openGameDetailsPeekView,
			callback,
		}
	)

	return React.createElement(UnableToJoinExperienceModal, {
		cancel = cancel,
		openGameDetailsPeekView = openGameDetailsPeekView,
		screenSize = screenSize,
		userPrimaryName = combinedName,
	})
end

return UnableToJoinExperienceModalContainer