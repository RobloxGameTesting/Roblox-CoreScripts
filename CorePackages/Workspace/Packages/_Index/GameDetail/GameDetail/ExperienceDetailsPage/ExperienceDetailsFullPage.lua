local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface

local FFlagSduiEdpRenderStarted = require(GameDetail.Flags.FFlagSduiEdpRenderStarted)
local ExperienceDetailsPageUtils = require(script.Parent.ExperienceDetailsPageUtils)
local ExperienceDetailsPageConstants = require(script.Parent.ExperienceDetailsPageConstants)
local ExperienceDetailsPageScopeFields = require(script.Parent.ExperienceDetailsPageScopeFields)
local fetchExperienceDetailsPage = require(script.Parent.fetchExperienceDetailsPage)
local getExperienceDetailsPageKey = require(script.Parent.getExperienceDetailsPageKey)
local removeGameDetailSessionIfDeparted = require(script.Parent.removeGameDetailSessionIfDeparted)
local useEdpFunctionallyReadyLogger = require(script.Parent.useEdpFunctionallyReadyLogger)
local createExperienceDetailsPageTimer = require(script.Parent.createExperienceDetailsPageTimer)
local ExperienceDetailsFallbackBannerImage = require(script.Parent.Fallback.ExperienceDetailsFallbackBannerImage)
local ExperienceDetailsFallbackFeed = require(script.Parent.Fallback.ExperienceDetailsFallbackFeed)
local ExperienceDetailsPersistentActionBar = require(script.Parent.ExperienceDetailsPersistentActionBar)

local Navigation = require(parent.Navigation)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useTokens = Foundation.Hooks.useTokens
local RoactServiceTags = require(parent.RoactServiceTags)
local AppSessionService = RoactServiceTags.AppSessionService
local useNavigation = require(parent.Navigation).useNavigation
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local DetailsPageLayout = require(parent.AppBlox).DetailsPageLayout
local AppPage = require(parent.RobloxAppEnums).AppPage
local DataHydration = require(parent.DataHydration)
local Responsive = require(parent.Responsive)
local useGetCurrentLegacyRoute = require(parent.DiscoveryRouting).useGetCurrentLegacyRoute

local GameDetailTelemetry = require(parent.GameDetailTelemetry)
local EDPTTIConstants = GameDetailTelemetry.EDPTTIConstants

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local UiStatus = SduiSharedUtilities.UiStatus
local usePublishContainerWidth = SduiSharedUtilities.usePublishContainerWidth
local useUiStatus = SduiSharedUtilities.useUiStatus
local FilterPlayWithReward = ExperienceDetailsPageScopeFields.FilterPlayWithReward
local IsTenFoot = ExperienceDetailsPageScopeFields.IsTenFoot

local CompositionTags = require(parent.AppComposition).CompositionTags

local SharedFlags = require(parent.SharedFlags)
local FFlagEDPTTIParityDefinitions = SharedFlags.FFlagEDPTTIParityDefinitions
local FFlagSduiPageEntryUseSharedHooks = SharedFlags.FFlagSduiPageEntryUseSharedHooks
local FFlagSduiContainerQueries = SharedFlags.FFlagSduiContainerQueries
local defineFastFlag = game:DefineFastFlag("SduiEdpPageScopeIsTenFoot", false)
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppEdpDirectionalGradientMidTransparency = SharedFlags.FFlagLuaAppEdpDirectionalGradientMidTransparency
local FFlagEnableSplitPaneEDPFix = SharedFlags.FFlagEnableSplitPaneEDPFix
local defineFastInt = game:DefineFastInt("EdpBannerAspectRatioTenths", 0)
local defineFastInt2 = game:DefineFastInt("EdpFullBleedOverlapOffset", 180)
local defineFastInt3 = game:DefineFastInt("EdpGradientTopBleedOffset", 120)
local defineFastInt4 = game:DefineFastInt("EdpBannerBottomVisiblePercent", 20)
local defineFastInt5 = game:DefineFastInt("EdpDirectionalFullBleedOverlapOffset", 195)
local defineFastInt6 = game:DefineFastInt("EdpDirectionalBannerBottomVisiblePercent", 50)

local defineFastInt7 = game:DefineFastInt("EdpDirectionalGradientMidTransparencyHundredths", 12)

local selectionGroup = {
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
}

local function ExperienceDetailsFullPage(props)
	local useExperienceDetailsFocusNavigation = require(GameDetail.FocusNavigation.useExperienceDetailsFocusNavigation)

	local universeId = ExperienceDetailsPageUtils.getUniverseId(props)
	local experienceDetailsPageKey = getExperienceDetailsPageKey(universeId)

	local ref = React.useRef(nil)
	usePageScopeRef(experienceDetailsPageKey)
	local result = React.useMemo(function()
		local result = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(props, "pageTimer")

		local v
		if FFlagEDPTTIParityDefinitions then
			v = result or createExperienceDetailsPageTimer(experienceDetailsPageKey, {
				page = "Untracked",
				category = EDPTTIConstants.EDP_IMPLEMENTATION.SDUI_FULL_PAGE,
			})
		else
			v = result or SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(experienceDetailsPageKey, {
				eventName = EDPTTIConstants.EDP_TTI_EVENT_NAME,
				metadata = {
					page = "Untracked",
					category = EDPTTIConstants.EDP_IMPLEMENTATION.SDUI_FULL_PAGE,
				},
				manualSurfaceReady = true,
			})
		end

		getSduiClientPageScope(experienceDetailsPageKey).set(
			SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY,
			v
		)
		return v
	end, {})

	if FFlagSduiEdpRenderStarted then
		result.logRenderStarted()
	end
	useEdpFunctionallyReadyLogger(result, universeId)

	local navigation = useNavigation()
	local roactService = useRoactService(AppSessionService)
	local tokens = useTokens()

	local getCurrentLegacyRoute = useGetCurrentLegacyRoute()

	local referralSource = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(props, "referralSource")
	local experienceJoinData = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(props, "experienceJoinData")
	local placeIdOverride = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(props, "placeIdOverride")
	React.useEffect(function()
		local sduiClientPageScope = getSduiClientPageScope(experienceDetailsPageKey)
		sduiClientPageScope.set("referralSource", referralSource)
		sduiClientPageScope.set("experienceJoinData", experienceJoinData)
		sduiClientPageScope.set("placeId", placeIdOverride)
		sduiClientPageScope.set("launchSource", "ExperienceDetailsPage")
		sduiClientPageScope.set(FilterPlayWithReward, nil)
		if defineFastFlag then
			sduiClientPageScope.set(IsTenFoot, isTenFootInterface())
		end
	end, { experienceDetailsPageKey, referralSource, experienceJoinData, placeIdOverride })

	local callback = React.useCallback(
		function()
			local currentLegacyRoute = getCurrentLegacyRoute()
			navigation.goBack()
			removeGameDetailSessionIfDeparted(roactService, currentLegacyRoute)
		end,
		{
			navigation,
			roactService,
			getCurrentLegacyRoute,
		}
	)

	React.useEffect(function()
		if universeId and result then
			fetchExperienceDetailsPage(universeId, result)
		end
	end, { universeId, result })

	local uiStatus = useUiStatus(experienceDetailsPageKey)
	React.useEffect(function()
		if uiStatus == UiStatus.Error and universeId then
			DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfo(universeId, function(p)
				return p == nil or p.creator == nil
			end)
			DataHydration.Game.getAgeRecommendationStore(false).getAndFetchAgeRecommendation(universeId)
		end
	end, { uiStatus, universeId })

	local refresh = React.useCallback(function()
		if universeId and result then
			fetchExperienceDetailsPage(universeId, result, true)
		end
	end, { universeId, result })

	local experienceDetailsFocusNavigation = useExperienceDetailsFocusNavigation(callback)

	local ref2
	if FFlagSduiContainerQueries then
		ref2 = usePublishContainerWidth(experienceDetailsPageKey, experienceDetailsFocusNavigation)
	else
		ref2 = experienceDetailsFocusNavigation
	end

	local isDirectional
	if FFlagLuaAppMediaGalleryGamepadSupport then
		isDirectional = Responsive.useLastInput() == Responsive.Input.Directional
	else
		isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	end

	local hideCloseButtonOnHeader = if FFlagEnableSplitPaneEDPFix then props.hideCloseButtonOnHeader == true else nil
	if FFlagEnableSplitPaneEDPFix then
		React.useEffect(function()
			getSduiClientPageScope(experienceDetailsPageKey).set(
				ExperienceDetailsPageScopeFields.HideCloseButtonOnHeader,
				hideCloseButtonOnHeader
			)
		end, { experienceDetailsPageKey, hideCloseButtonOnHeader })
	end

	local showBottomActionBar
	local currentIsDirectional = isDirectional
	if FFlagEnableSplitPaneEDPFix then
		showBottomActionBar = props.showBottomActionBar == true
		currentIsDirectional = isDirectional or showBottomActionBar
	end

	if universeId == nil then
		return nil
	end

	return React.createElement(DetailsPageLayout.Root, {
		ref = ref2,
		onClose = if currentIsDirectional or hideCloseButtonOnHeader then nil else callback,
		selectionGroup = selectionGroup,
		fullBleedAspectRatio = if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional and defineFastInt > 0
			then defineFastInt / 10
			else nil,

		fullBleedOverlapOffset =
			if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional then defineFastInt5 else defineFastInt2,

		gradientTopBleedOffset = if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional then defineFastInt3 else nil,

		gradientMidTransparency = if FFlagLuaAppEdpDirectionalGradientMidTransparency and FFlagLuaAppMediaGalleryGamepadSupport and isDirectional
			then defineFastInt7 / 100
			else nil,

		bannerBottomVisiblePercent = if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional
			then defineFastInt6 / 100
			else defineFastInt4 / 100,
		reserveHeaderBarSpace = if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional then false else nil,
		disableFocusNavEngineScroll = if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional then true else nil,

		fullBleedContent = React.createElement(SduiFeatureEntryPoint, {
			appPage = AppPage.ExperienceDetail,
			configKey = experienceDetailsPageKey,
			identifier = ExperienceDetailsPageConstants.EDP_BANNER_IMAGE_IDENTIFIER,
			loadTimer = result,
			Size = UDim2.fromScale(1, 1),
			loadingSlot = React.createElement(ExperienceDetailsFallbackBannerImage.Skeleton),
			errorSlot = React.createElement(ExperienceDetailsFallbackBannerImage.Error, {
				universeId = universeId,
			}),
		}),
	}, {
		Header = if currentIsDirectional
			then nil
			else React.createElement(DetailsPageLayout.Header, {
				closeIconName = Foundation.Enums.IconName.X,
				backgroundColor = tokens.Color.Surface.Surface_300,
				fullWidthContent = true,
			}, {
				StickyHeaderContent = React.createElement(SduiFeatureEntryPoint, {
					appPage = AppPage.ExperienceDetail,
					configKey = experienceDetailsPageKey,
					identifier = ExperienceDetailsPageConstants.EDP_STICKY_HEADER_IDENTIFIER,
					loadTimer = result,
					shouldDisplayLoading = false,
					shouldDisplayError = false,
					Size = UDim2.fromScale(1, 1),
					AutomaticSize = Enum.AutomaticSize.None,
				}),
			}),
		Content = React.createElement(DetailsPageLayout.Content, { scrollingFrameRef = ref }, {
			Feed = React.createElement(SduiPageEntryPoint, {
				appPage = AppPage.ExperienceDetail,
				configKey = experienceDetailsPageKey,
				identifier = if FFlagSduiPageEntryUseSharedHooks
					then ExperienceDetailsPageConstants.EDP_FEED_IDENTIFIER
					else ExperienceDetailsPageUtils.getResolvedIdentifier(
						experienceDetailsPageKey,
						ExperienceDetailsPageConstants.EDP_FEED_IDENTIFIER_SUFFIX
					),
				pageTimer = result,
				includeNavigationHeaderBar = false,
				scrollingFrameRef = ref,
				scrollToSelectionRevealOnly =
					if FFlagLuaAppMediaGalleryGamepadSupport and isDirectional then true else nil,

				backgroundStyle = tokens.Color.None,
				disableRootPadding = true,
				clipsDescendantsOverride = false,
				contentTag = CompositionTags.ContentRegion.Body,
				loadingSlot = React.createElement(ExperienceDetailsFallbackFeed.Skeleton, {
					universeId = universeId,
					launchSource = "ExperienceDetailsPage",
					isSmallScreen = false,
					referralSource = referralSource,
					experienceJoinData = experienceJoinData,
					placeIdOverride = placeIdOverride,
				}),
				errorSlot = React.createElement(ExperienceDetailsFallbackFeed.Error, {
					universeId = universeId,
					refresh = refresh,
					launchSource = "ExperienceDetailsPage",
					isSmallScreen = false,
					referralSource = referralSource,
					experienceJoinData = experienceJoinData,
					placeIdOverride = placeIdOverride,
				}),
				snackbarPortalLayoutOrder = 2147483647,
			}),
		}),
		Actions = if FFlagEnableSplitPaneEDPFix and showBottomActionBar
			then React.createElement(DetailsPageLayout.Actions, {}, {
				ActionBar = React.createElement(ExperienceDetailsPersistentActionBar, {
					universeId = universeId,
					configKey = experienceDetailsPageKey,
					loadTimer = result,
					launchSource = "ExperienceDetailsPage",
					referralSource = referralSource,
					experienceJoinData = experienceJoinData,
					placeIdOverride = placeIdOverride,
					showOutline = false,
				}),
			})
			else nil,
	})
end

return React.memo(ExperienceDetailsFullPage)