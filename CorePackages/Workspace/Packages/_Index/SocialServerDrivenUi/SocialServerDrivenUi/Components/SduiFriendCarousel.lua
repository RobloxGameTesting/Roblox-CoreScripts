local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local AppPage = require(parent.RobloxAppEnums).AppPage
local DiscoveryTypes = require(parent.DiscoveryTypes)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local SocialCarousel = require(parent.SocialCarousel)

local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP
local OpenProfileQRCodePageBridge = require(SocialServerDrivenUi.System.OpenProfileQRCodePageBridge)

local FFlagFlyoutHideFriendsHeader = SocialCarousel.Flags.FFlagFlyoutHideFriendsHeader
local FFlagLuaAppCompositionAlways = SharedFlags.FFlagLuaAppCompositionAlways
local FFlagMobileGameJoinCardVideo = SharedFlags.FFlagMobileGameJoinCardVideo
local FFlagLuaAppFriendsSortHeaderByPosition = SharedFlags.FFlagLuaAppFriendsSortHeaderByPosition
local FFlagLuaAppHomeFriendsRemoveItemImpressions = SharedFlags.FFlagLuaAppHomeFriendsRemoveItemImpressions
local FFlagSocialCarouselShareQREnabled = SharedFlags.FFlagSocialCarouselShareQREnabled

local FIntLuaAppFriendsSortHeaderMaxHiddenPosition = SharedFlags.FIntLuaAppFriendsSortHeaderMaxHiddenPosition

local SORT_INDEX_SELECTION_ORDER_MULTIPLIER = DiscoveryTypes.Constants.SORT_INDEX_SELECTION_ORDER_MULTIPLIER
local SORT_SELECTION_ORDER_BASE = DiscoveryTypes.Constants.SORT_SELECTION_ORDER_BASE

local function getShouldHideCarouselHeader(analyticsField: number) -- 1 equivalent call inferred from this helper
	if analyticsField > FIntLuaAppFriendsSortHeaderMaxHiddenPosition then
		return false
	end

	return FFlagFlyoutHideFriendsHeader and FlyoutSidePanelIXP.isFriendsSortHeaderHiddenInFlyoutIxp()
end

local function SduiFriendCarousel(props)
	local analyticsField = tonumber(findAnalyticsField(
		"collectionPosition",
		props.analyticsContext.analyticsData or {},
		-1
	))
		or -1

	local sortAnalyticsData = React.useMemo(
		function()
			return {
				sortIndex = analyticsField,
				appPage = props.sduiContext.appPage,
				sortId = props.sortId,
				startRow = props.startRow,
			}
		end,
		{
			analyticsField,
			props.sduiContext.appPage,
			props.sortId,
			props.startRow,
		}
	)

	return React.createElement(SocialCarousel.Entry, {
		unifiedLogging = {
			sortIndex = analyticsField,
			appPage = props.sduiContext.appPage,
			sortId = props.sortId or "",
			scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
			impressionTag = "HomeFriendCarousel",
			skipItemImpressionsLog = if FFlagLuaAppHomeFriendsRemoveItemImpressions then true else nil,
		},
		sortAnalyticsData = sortAnalyticsData,
		refreshSignal = props.refreshSignal,
		selectionOrderBase = SORT_SELECTION_ORDER_BASE + analyticsField * SORT_INDEX_SELECTION_ORDER_MULTIPLIER,
		source = SocialCarousel.Constants.ANALYTICS.SRC.HOMEPAGE_FRIENDS_CAROUSEL,
		hideCarouselHeader = if FFlagLuaAppFriendsSortHeaderByPosition
			then getShouldHideCarouselHeader(analyticsField) -- inferred equivalent call
			elseif FFlagFlyoutHideFriendsHeader and FlyoutSidePanelIXP.isFriendsSortHeaderHiddenInFlyoutIxp() then true
			else nil,

		appCompositionEnabled = if FFlagLuaAppCompositionAlways then true else props.sduiContext.appCompositionEnabled,
		navigateToQRCodePage =
			if FFlagSocialCarouselShareQREnabled then OpenProfileQRCodePageBridge.requestOpen else nil,

		isJoinCardVideoEnabled = if FFlagMobileGameJoinCardVideo then props.sduiContext.appPage == AppPage.Home else nil,

		videoPlaybackContext = if FFlagMobileGameJoinCardVideo then props.sduiContext.videoPlaybackContext else nil,
	})
end

return SduiFriendCarousel