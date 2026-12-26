local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local AppBlox = require(parent.AppBlox)
local InputUi = require(parent.InputUi)
local Navigation = require(parent.Navigation)
local NavigationRodux = require(parent.NavigationRodux)
local AppPage = require(parent.RobloxAppEnums).AppPage
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local SharedFlags = require(parent.SharedFlags)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useLocalization = Localization.Hooks.useLocalization

local TextKeys = require(ProfilePlatform.Common.TextKeys)

local Analytics = MomentsCommon.Analytics
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local EventNames = Analytics.EventNames
local makeProfileTileFields = require(ProfilePlatform.Analytics.makeProfileTileFields)

local MomentGridItem = require(script.Parent.MomentGridItem)
local MomentsCarouselMediaProvider = require(script.Parent.MomentsCarouselMediaProvider)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local Constants = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local ProfileModalView = require(ProfilePlatform.Components.ProfilePlatformViewAdaptor.ProfileModalView)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useUserMoments = require(ProfilePlatform.Hooks.useUserMoments)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useProfileCardWidth = require(ProfilePlatform.Hooks.useProfileCardWidth)
local hooksUseProfileCardWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileCardWidth

local UserProfiles = require(parent.UserProfiles)
local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch
local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode

local FullscreenPageWithSafeArea = AppBlox.FullscreenPageWithSafeArea
local ScrollingGridView = MomentsCommon.ScrollingGridView
local useNavigation = Navigation.useNavigation
local useNavigationFocus = Navigation.useNavigationFocus
local useStyle = UIBlox.Core.Style.useStyle
local useScreenSize = RobloxAppHooks.useScreenSize
local useStatusBarHeight = MomentsCommon.Hooks.useStatusBarHeight
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local getSafeAreaSize = InputUi.getSafeAreaSize

local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local FFlagSwitchProfileWidthHookToSocialCommon = SharedFlags.FFlagSwitchProfileWidthHookToSocialCommon
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local isPlayableVideoMoment = require(script.Parent.isPlayableVideoMoment)
local FFlagAXEnableProfileTab = SharedFlags.FFlagAXEnableProfileTab
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagProfileMomentsFeedRootRoute = SharedFlags.FFlagProfileMomentsFeedRootRoute
local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagProfileRenderAvatarMoments = SharedFlags.FFlagProfileRenderAvatarMoments
local FFlagProfileMomentSceneOutfitPoster = SharedFlags.FFlagProfileMomentSceneOutfitPoster
local FFlagProfileMomentsLoadFailureAnalytics = require(ProfilePlatform.Flags.FFlagProfileMomentsLoadFailureAnalytics)

local v = FFlagProfileMomentsFeedRootRoute and FFlagEnableArgus and FFlagProfileRenderAvatarMoments
local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local v2 = FFlagProfileMomentsFeedRootRoute or FFlagProfileRenderAvatarMoments

local View = Foundation.View
local IconButton = Foundation.IconButton
local ButtonSize = Foundation.Enums.ButtonSize
local IconName = Foundation.Enums.IconName
local useTokens = Foundation.Hooks.useTokens

local ChevronLargeLeft = IconName.ChevronLargeLeft

local v3 = table.freeze({})

local function MomentsGridPage()
	local navigation = useNavigation()
	local dispatch
	if v2 then
		dispatch = useDispatch()
	end
	local param = navigation.getParam("extraProps")
	local style = useStyle()
	local theme = style.Theme
	local tokens = useTokens()
	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

	local profileWrapperContext = if FFlagAXEnableProfileTab then useProfileWrapperContext() else nil

	local forceFullView = if FFlagAXEnableProfileTab then profileWrapperContext.forceFullView == true else nil

	local screenSize = useScreenSize()
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local safeAreaSize = getSafeAreaSize(screenSize, result)
	local statusBarHeight = useStatusBarHeight()

	local viewWidth
	if FFlagProfilePlatformNewProfileHeader then
		viewWidth = if FFlagSwitchProfileWidthHookToSocialCommon
			then hooksUseProfileCardWidth()
			else useProfileCardWidth(isWide)
	else
		viewWidth = math.min(safeAreaSize.X.Offset, Constants.MAXIMUM_CONTAINER_WIDTH)
	end

	local profileId = if param then param.profileId else nil

	local userIds = React.useMemo(function()
		return if profileId ~= nil then { profileId } else {}
	end, { profileId })
	local userProfilesFetch = useUserProfilesFetch({
		userIds = userIds,
		query = UserProfiles.Queries.userProfilesCombinedNameUsernameAndIsVerifiedByUserIds,
	})
	local combinedName
	if userProfilesFetch.data ~= nil and profileId ~= nil then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, profileId)
	end

	local username
	if userProfilesFetch.data ~= nil and profileId ~= nil then
		username = UserProfiles.Selectors.getUsernameFromId(userProfilesFetch.data, profileId)
	end

	local userMoments = useUserMoments(profileId)
	local moments = userMoments.moments
	local hasMore = userMoments.hasMore
	local loadMore = userMoments.loadMore

	local localization = useLocalization({ feedEndTitle = TextKeys.MomentsFeedEndTitle })
	local appPolicy = useAppPolicy(function(p)
		return p.getEnableContinuousLoad()
	end)

	local activeIndex, setActiveIndex = React.useState(nil)
	local ref
	if FFlagMomentsOptimisticProfilePending then
		ref = React.useRef(nil)
	end

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if not ref2.current and #moments > 0 and profileId ~= nil then
			ref2.current = true
			fireAnalyticsEvent(EventNames.ProfileScreenImpression, {
				userId = profileId,
				momentsCount = tostring(#moments),
			})
		end
	end, { moments, profileId })

	React.useEffect(function()
		if not FFlagProfileMomentsLoadFailureAnalytics and userMoments.hasFailed and profileId ~= nil then
			fireAnalyticsEvent(EventNames.ProfileLoadFailed, { userId = profileId })
		end
	end, { userMoments.hasFailed, profileId })

	local callback = React.useCallback(function()
		navigation.goBack()
	end, { navigation.goBack })

	local callback2 = React.useCallback(function(initialIndex: number)
		local moment = moments[initialIndex]
		if moment and profileId then
			local profileTileInteractionFields = makeProfileTileFields.makeProfileTileInteractionFields(
				moment,
				profileId,
				"grid",
				initialIndex
			)
			if profileTileInteractionFields then
				fireAnalyticsEvent(EventNames.ProfileMomentSelected, profileTileInteractionFields)
			end
		end
		local extraProps = {
			targetUserId = tonumber(profileId) or 0,
			initialIndex = initialIndex,
			initialMomentId = if FFlagMomentsOptimisticProfilePending and moment ~= nil then moment.momentId else nil,
		}
		if FFlagMomentsOptimisticProfilePending and ref ~= nil and ref.current ~= nil then
			ref.current.release()
		end
		if v2 then
			local v4 = {
				name = if v then AppPage.MomentsImmersive else AppPage.ProfileMomentsFeed,
				extraProps = extraProps,
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v4))
			else
				dispatch(NavigateDown(v4))
			end
		else
			navigation.navigate(Enums.Screens.MomentsFeed, { extraProps = extraProps })
		end
	end, { navigation, dispatch, profileId, moments })

	local renderItem = React.useCallback(function(moment, index: number)
		return React.createElement(MomentGridItem, {
			moment = moment,
			isActive = activeIndex == index,
			userId = profileId,
			index = index,
			onActivated = function()
				callback2(index)
			end,
			onHoverChanged = function(flag: boolean)
				setActiveIndex(function(p: number?): number?
					if flag then
						return index
					elseif p == index then
						return nil
					end
					return p
				end)
			end,
		})
	end, { callback2, activeIndex, profileId })

	local renderEmptyState = React.useCallback(function()
		return React.createElement(View, {
			tag = "col align-x-center align-y-center grow size-full",
		})
	end, {})

	local subtitle = if username ~= nil and username ~= "" then `@{username}` else nil

	local header = React.createElement(View, {
		Size = UDim2.new(1, 0, 0, 56),
		padding = {
			left = UDim.new(0, tokens.Padding.Large),
			right = UDim.new(0, tokens.Padding.Large),
		},
		tag = "row align-x-left align-y-center gap-small",
	}, {
		BackButton = React.createElement(IconButton, {
			LayoutOrder = 1,
			icon = ChevronLargeLeft,
			size = ButtonSize.Medium,
			onActivated = callback,
		}),
		User = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(0, 0, 1, 0),
			tag = "grow",
		}, {
			UserTile = React.createElement(UserTile, {
				userId = profileId or "",
				title = combinedName,
				subtitle = subtitle,
				layoutMode = LayoutMode.wide,
				userPresenceType = nil,
				avatarSize = UDim2.fromOffset(40, 40),
				titleStyle = tokens.Typography.HeadingSmall,
				subtitleStyle = tokens.Typography.BodyMedium,
				isTitleLoading = combinedName == nil,
				isSubtitleLoading = username == nil,
			}),
		}),
	})

	local result2 = React.useMemo(function(): boolean
		for _, moment in moments do
			if if FFlagProfileMomentSceneOutfitPoster then isPlayableVideoMoment(moment) else moment.metadata.captureType == Enum.CaptureType.Video then
				return true
			end
		end
		return false
	end, { moments })

	local navigationFocus = useNavigationFocus()

	local moment = if activeIndex ~= nil then moments[activeIndex] else nil

	local playbackActive
	if FFlagProfileMomentSceneOutfitPoster then
		playbackActive = moment ~= nil and isPlayableVideoMoment(moment) and navigationFocus
	else
		playbackActive = moment ~= nil and moment.metadata.captureType == Enum.CaptureType.Video and navigationFocus
	end

	local footer
	if #moments > 0 then
		footer = React.createElement(Foundation.Text, {
			Text = localization.feedEndTitle,
			tag = "auto-xy padding-large text-body-medium text-align-x-center content-muted",
		})
	end

	local grid = React.createElement(View, {
		padding = {
			left = UDim.new(0, tokens.Padding.Large),
			right = UDim.new(0, tokens.Padding.Large),
			top = UDim.new(0, tokens.Padding.Large),
			bottom = UDim.new(0, tokens.Padding.Large),
		},
		tag = "grow size-full-0",
	}, {
		ScrollingGridView = React.createElement(ScrollingGridView, {
			aspectRatio = 1.5,
			items = moments,
			itemConfig = {
				padding = 8,
				maxItemsPerRow = 3,
				minItemsPerPage = 9,
				minItemWidth = 100,
			},
			renderItem = renderItem,
			renderEmptyState = renderEmptyState,
			shouldShowShowMoreButton = hasMore,
			showMoreButtonText = "Show More",
			onShowMoreCallback = loadMore,
			enableInfiniteScroll = if appPolicy then true else nil,
			footer = footer,
		}),
	})

	local grid2 = if result2
		then React.createElement(MomentsCarouselMediaProvider, {
			moments = if playbackActive then moments else v3,
			activeIndex = activeIndex or 1,
			playbackActive = playbackActive,
			handoffRef = if FFlagMomentsOptimisticProfilePending then ref else nil,
		}, { Grid = grid })
		else grid

	if FFlagAXEnableProfileTab and forceFullView then
		return React.createElement(View, {
			backgroundStyle = {
				Color3 = theme.BackgroundDefault.Color,
				Transparency = theme.BackgroundDefault.Transparency,
			},
			padding = { top = UDim.new(0, statusBarHeight + tokens.Padding.XLarge) },
			tag = "col gap-medium size-full",
		}, {
			Header = header,
			Grid = grid2,
		})
	end

	if isWide then
		local v4 = 56 + tokens.Padding.XLarge
		return React.createElement(ProfileModalView, {
			topBarHeight = 56,
			viewWidth = viewWidth,
			navigateBack = callback,
			renderTopBar = function()
				return React.createElement(View, {
					Size = UDim2.new(1, 0, 0, v4),
					padding = { top = UDim.new(0, tokens.Padding.XLarge) },
					tag = "col",
				}, { Header = header })
			end,
			renderContent = function()
				return React.createElement(View, {
					padding = { top = UDim.new(0, v4) },
					tag = "col size-full",
				}, { Grid = grid2 })
			end,
		})
	end

	return React.createElement(FullscreenPageWithSafeArea, {
		includeStatusBar = true,
		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = theme.BackgroundDefault.Transparency,
	}, {
		Content = React.createElement(View, {
			padding = {
				top = UDim.new(0, tokens.Padding.XLarge),
			},
			tag = "col gap-medium size-full",
		}, {
			Header = header,
			Grid = grid2,
		}),
	})
end

return MomentsGridPage