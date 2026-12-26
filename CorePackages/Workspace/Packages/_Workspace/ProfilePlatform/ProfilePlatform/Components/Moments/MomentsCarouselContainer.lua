local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Navigation = require(parent.Navigation)
local NavigationRodux = require(parent.NavigationRodux)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)
local AppPage = require(parent.RobloxAppEnums).AppPage
local MomentsCommon = require(parent.MomentsCommon)

local MomentsCarousel = require(script.Parent.MomentsCarousel)
local useUserMoments = require(ProfilePlatform.Hooks.useUserMoments)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local Enums = require(ProfilePlatform.Common.Enums)
local makeProfileTileFields = require(ProfilePlatform.Analytics.makeProfileTileFields)

local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local eventNames = MomentsCommon.Analytics.EventNames

local useNavigation = Navigation.useNavigation
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagProfileMomentsFeedRootRoute = SharedFlags.FFlagProfileMomentsFeedRootRoute
local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagProfileRenderAvatarMoments = SharedFlags.FFlagProfileRenderAvatarMoments
local FFlagProfileMomentsLoadFailureAnalytics = require(ProfilePlatform.Flags.FFlagProfileMomentsLoadFailureAnalytics)

local v = FFlagProfileMomentsFeedRootRoute and FFlagEnableArgus and FFlagProfileRenderAvatarMoments
local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local v2 = FFlagProfileMomentsFeedRootRoute or FFlagProfileRenderAvatarMoments

local function MomentsCarouselContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local navigation = useNavigation()
	local dispatch
	if v2 then
		dispatch = useDispatch()
	end

	local profileId = profileWrapperContext.profileId
	local userMoments = useUserMoments(profileId)
	local moments = userMoments.moments

	if FFlagProfileMomentsLoadFailureAnalytics then
		React.useEffect(function()
			if userMoments.hasFailed and profileId ~= nil then
				fireAnalyticsEvent(eventNames.ProfileLoadFailed, { userId = profileId })
			end
		end, { userMoments.hasFailed, profileId })
	end

	local onActivateHeader = React.useCallback(function()
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.MomentsSeeAll)
		navigation.navigate(Enums.Screens.MomentsAll, {
			extraProps = { profileId = profileId },
		})
	end, { profileAnalyticsContext, navigation, profileId })

	local onSelectMoment = React.useCallback(function(initialIndex: number)
		local moment = moments[initialIndex]
		if moment and profileId then
			local profileTileInteractionFields = makeProfileTileFields.makeProfileTileInteractionFields(
				moment,
				profileId,
				"carousel",
				initialIndex
			)
			if profileTileInteractionFields then
				fireAnalyticsEvent(eventNames.ProfileMomentSelected, profileTileInteractionFields)
			end
		end
		local extraProps = {
			targetUserId = tonumber(profileId) or 0,
			initialIndex = initialIndex,
			initialMomentId = if FFlagMomentsOptimisticProfilePending and moment ~= nil then moment.momentId else nil,
		}
		if v2 then
			local v3 = {
				name = if v then AppPage.MomentsImmersive else AppPage.ProfileMomentsFeed,
				extraProps = extraProps,
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v3))
			else
				dispatch(NavigateDown(v3))
			end
		else
			navigation.navigate(Enums.Screens.MomentsFeed, { extraProps = extraProps })
		end
	end, { profileAnalyticsContext, navigation, dispatch, profileId, moments })

	local onTileImpression = React.useCallback(function(key: number)
		local moment = moments[key]
		if moment and profileId and moment.recommendationMetadata then
			local profileTileImpressionFields = makeProfileTileFields.makeProfileTileImpressionFields(
				moment,
				profileId,
				"carousel",
				key
			)
			if profileTileImpressionFields then
				fireAnalyticsEvent(eventNames.ProfileMomentTileImpression, profileTileImpressionFields)
			end
		end
	end, { profileId, moments })

	if #moments == 0 then
		return React.None
	end

	return React.createElement(MomentsCarousel, {
		layoutOrder = props.layoutOrder,
		moments = moments,
		onActivateHeader = onActivateHeader,
		onSelectMoment = onSelectMoment,
		onTileImpression = onTileImpression,
	})
end

return MomentsCarouselContainer