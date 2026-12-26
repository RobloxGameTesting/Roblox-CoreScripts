local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FFlagBuildExperienceAnalytics = SharedFlags.FFlagBuildExperienceAnalytics

local FullscreenPageWithSafeArea = require(parent.AppBlox).FullscreenPageWithSafeArea
local View = Foundation.View

local AudienceConfigurationContent = require(BuildExperience.Components.GameConfigurations.AudienceConfigurationContent.AudienceConfigurationContent)
local PrivateInvitesPickerContainer = require(BuildExperience.Components.PrivateInvitesPicker.PrivateInvitesPickerContainer)
local PrivateInvitesPickerHost = require(BuildExperience.Components.PrivateInvitesPicker.PrivateInvitesPickerHost)

local PrivateInvitesManagementContainer = require(BuildExperience.Components.GameConfigurations.PrivateInvitesManagement.PrivateInvitesManagementContainer)
local BuildOverflowMenuPage = require(script.Parent.BuildOverflowMenuPage)
local OverflowMenuPageShell = require(script.Parent.OverflowMenuPageShell)
local TitleDescriptionPage = require(BuildExperience.Components.TitleDescriptionPage.TitleDescriptionPage)
local MediaSelectionPage = require(BuildExperience.Components.MediaSelectionPage.MediaSelectionPage)
local MonetizationPageContainer = require(BuildExperience.Components.MonetizationPage.MonetizationPageContainer)
local FFlagBuildPublishNavigationSheet = require(BuildExperience.Flags.FFlagBuildPublishNavigationSheet)
local FFlagBuildExperiencePageImpressions = require(BuildExperience.Flags.FFlagBuildExperiencePageImpressions)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)
local BuildNavigationParams = require(BuildExperience.utils.BuildNavigationParams)
local useNavigationFocus = Navigation.useNavigationFocus
local GameInfoUtils = require(BuildExperience.utils.GameInfoUtils)
local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local useBuildPageLayout = require(BuildExperience.utils.useBuildPageLayout)
local useOnScreenKeyboardVisible = require(BuildExperience.utils.useOnScreenKeyboardVisible)

local useTokens = Foundation.Hooks.useTokens
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)
local FFlagBuildExperienceChatOpenId = require(BuildExperience.Flags.FFlagBuildExperienceChatOpenId)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)

local screens = {
	BuildPublish = "BuildPublish",
	BuildSettings = "BuildSettings",
	BuildAudience = "BuildAudience",
	BuildPrivateInvitesPicker = "BuildPrivateInvitesPicker",
	BuildPlaytestInviteManagement = "BuildPlaytestInviteManagement",
	BuildTitleDescription = "BuildTitleDescription",
	BuildVersionTitleDescription = "BuildVersionTitleDescription",
	BuildMediaSelection = "BuildMediaSelection",
	BuildMonetization = "BuildMonetization",
	BuildStats = "BuildStats",
}
local state = {
	publish = screens.BuildPublish,
	settings = screens.BuildSettings,
}
if FFlagBuildExperienceMonetizationNativeUI then
	state.monetization = screens.BuildMonetization
end
if FFlagBuildExperienceAnalytics then
	state.stats = screens.BuildStats
end
local function normalizeTarget(target)
	if target == nil then
		return nil
	end

	return {
		universeId = target.universeId,
		placeId = target.placeId,
		sessionId = target.sessionId,
		experienceName = target.experienceName,
		gameIcon = target.gameIcon,
		isNewGameTarget = target.isNewGameTarget,
		chatOpenId = if FFlagBuildExperienceChatOpenId then target.chatOpenId else nil,
	}
end

local function getTargetWithGameInfo(target, gameInfo, loading: string)
	if target == nil then
		return target
	end

	local gameInfo2 = if GameInfoUtils.isGameInfoReady(gameInfo) then gameInfo else nil
	local creator = if gameInfo2 then gameInfo2.creator else nil
	local gameInfoName = GameInfoUtils.getGameInfoName(gameInfo)
	return {
		universeId = target.universeId,
		placeId = target.placeId or (if gameInfo2 then tonumber(gameInfo2.rootPlaceId) else nil),
		sessionId = target.sessionId,
		experienceName = gameInfoName,
		description = if gameInfo2 then gameInfo2.description or "" else loading,
		creatorName = if creator and creator.name ~= "" then creator.name else loading,
		gameIcon = target.gameIcon,
		isCreatorVerified = if creator then creator.hasVerifiedBadge == true else false,
		isNewGameTarget = target.isNewGameTarget,
	}
end

local function BuildFullscreenPage(props)
	local buildPageLayout = useBuildPageLayout()

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar and props.hideBottomBar ~= true,
		includeStatusBar = true,
	}, { Page = props.pageContent })
end

local function BuildSheetPage(props)
	local tokens = useTokens()

	return React.createElement(View, {
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_0.Transparency,
		tag = "size-full",
	}, { Page = props.pageContent })
end

local function ConfigurationScreen(props, page: string, testId: string)
	local localization = useLocalization({ loading = LocalizationStrings.BUILD_MENU_LOADING })
	local loading = localization.loading
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression(page, target)
	end
	local gameInfo = GameInfoUtils.useGameInfo(if target then target.universeId else nil)
	local target2 = getTargetWithGameInfo(target, gameInfo, loading)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression(
			"version-history",
			target2,
			state2 and target2 ~= nil and target2.placeId ~= nil
		)
	end

	local onClose = React.useCallback(function()
		if screenProps.onClose then
			screenProps.onClose()
		else
			navigation.goBack()
		end
	end, { navigation, screenProps.onClose })
	local onOpenAudiencePage = React.useCallback(function()
		if screenProps.onOpenAudiencePage then
			screenProps.onOpenAudiencePage()
		else
			navigation.navigate(screens.BuildAudience, { target = target2 })
		end
	end, { navigation, screenProps.onOpenAudiencePage, target2 })
	local onOpenTitleDescriptionPage = React.useCallback(function()
		if not GameInfoUtils.isTitleDescriptionReady(gameInfo) then
			return
		end
		if screenProps.onOpenTitleDescriptionPage then
			screenProps.onOpenTitleDescriptionPage()
		else
			navigation.navigate(screens.BuildTitleDescription, { target = target2 })
		end
	end, { gameInfo, navigation, screenProps.onOpenTitleDescriptionPage, target2 })
	local onOpenMediaSelectionPage = React.useCallback(function()
		if screenProps.onOpenMediaSelectionPage then
			screenProps.onOpenMediaSelectionPage()
		else
			navigation.navigate(screens.BuildMediaSelection, { target = target2 })
		end
	end, { navigation, screenProps.onOpenMediaSelectionPage, target2 })
	local onOpenVersionTitleDescriptionPage = React.useCallback(function()
		if target2 == nil or target2.placeId == nil then
			return
		end
		if screenProps.onOpenVersionTitleDescriptionPage then
			screenProps.onOpenVersionTitleDescriptionPage()
		else
			navigation.navigate(screens.BuildVersionTitleDescription, { target = target2 })
		end
	end, { navigation, screenProps.onOpenVersionTitleDescriptionPage, target2 })
	local onOpenVersionHistory = React.useCallback(function()
		if target2 == nil or target2.placeId == nil then
			return
		end
		if screenProps.onOpenVersionHistory then
			screenProps.onOpenVersionHistory()
		else
			setState2(true)
		end
	end, { screenProps.onOpenVersionHistory, target2 })

	local v = if FFlagBuildExperienceMonetizationNativeUI
		then React.useCallback(function()
			navigation.navigate(screens.BuildMonetization, { target = target2 })
		end, { navigation, target2 })
		else nil

	local onClose2 = React.useCallback(function()
		setState2(false)
	end, {})
	local onAgentRollbackStarted = React.useCallback(function()
		setState2(false)
		onClose()
	end, { onClose })
	local callback = React.useCallback(function()
		setState(true)
	end, {})
	local onClose3 = React.useCallback(function()
		setState(false)
	end, {})
	local callback2 = React.useCallback(function()
		navigation.navigate(screens.BuildPlaytestInviteManagement, { target = target2 })
	end, { navigation, target2 })

	local onInvitesSent = React.useCallback(function()
		setState(false)
		callback2()
	end, { callback2 })

	local isSettings = page == "settings"

	local pageContent
	if target2 ~= nil then
		pageContent = React.createElement(BuildOverflowMenuPage, {
			page = page,
			target = target2,
			testId = testId,
			onClose = onClose,
			onOpenAudiencePage = onOpenAudiencePage,
			onOpenTitleDescriptionPage = onOpenTitleDescriptionPage,
			onOpenMediaSelectionPage = onOpenMediaSelectionPage,
			onOpenMonetizationPage = if FFlagBuildExperienceMonetizationNativeUI and isSettings then v else nil,

			onOpenVersionTitleDescriptionPage = onOpenVersionTitleDescriptionPage,
			onOpenVersionHistory = onOpenVersionHistory,
			onOpenPlaytestPicker = if isSettings then callback else nil,
			onOpenPlaytestManagement = if isSettings then callback2 else nil,
			showPreviewButton = screenProps.showPreviewButton,
		})
	end

	local page2
	if screenProps.onClose then
		page2 = React.createElement(BuildSheetPage, { pageContent = pageContent })
	else
		page2 = React.createElement(BuildFullscreenPage, { pageContent = pageContent })
	end

	return React.createElement(React.Fragment, nil, {
		Page = page2,
		Picker = if state and target2 ~= nil
			then React.createElement(PrivateInvitesPickerHost, {
				universeId = target2.universeId,
				onClose = onClose3,
				onInvitesSent = onInvitesSent,
			})
			else nil,

		VersionHistory = if state2 and target2 ~= nil and target2.placeId ~= nil
			then React.createElement(require(BuildExperience.Components.VersionHistory.VersionHistoryContainer), {
				universeId = target2.universeId,
				placeId = target2.placeId,
				sessionId = target2.sessionId,
				isOpen = true,
				onClose = onClose2,
				onAgentRollbackStarted = onAgentRollbackStarted,
				testId = "build-publish-version-history",
			})
			else nil,
	})
end

local function BuildPublishScreen(props)
	return ConfigurationScreen(props, "publish", "BuildPage.publish.Page")
end

local function BuildSettingsScreen(props)
	return ConfigurationScreen(props, "settings", "BuildPage.settings.Page")
end

local function resolveSubPageDismiss(navigation, onClose) -- 4 equivalent calls inferred from this helper
	if
		FFlagBuildPublishNavigationSheet
		and onClose ~= nil
		and BuildNavigationParams.getShouldDismissOnBack(navigation)
	then
		return onClose
	end
	return navigation.goBack
end

local function BuildMonetizationScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("monetization", target)
	end

	local subPageDismiss = resolveSubPageDismiss(navigation, screenProps.onClose) -- inferred equivalent call
	local onComposerActivated
	if FFlagBuildExperienceMonetizationNativeUI and screenProps.onClose == nil then
		onComposerActivated = props.onComposerActivated or subPageDismiss
	else
		onComposerActivated = screenProps.onClose or subPageDismiss
	end

	local isDictationSurfaceVisible = if FFlagBuildExperienceComposerDictation then useNavigationFocus() else nil

	local pageContent = React.createElement(MonetizationPageContainer, {
		onClose = subPageDismiss,
		onComposerActivated = onComposerActivated,
		isDictationSurfaceVisible = isDictationSurfaceVisible,
		placeId = if target ~= nil then target.placeId else nil,
		sessionId = if target ~= nil then target.sessionId else nil,
		universeId = if target ~= nil then target.universeId else nil,
	})

	if screenProps.onClose then
		return (React.createElement(BuildSheetPage, { pageContent = pageContent }))
	end
	return (React.createElement(BuildFullscreenPage, { pageContent = pageContent }))
end

local function BuildAudienceScreen(props)
	local localization = useLocalization({ audience = LocalizationStrings.BUILD_MENU_AUDIENCE })
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("audience", target)
	end

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local pageContent
	if target ~= nil then
		pageContent = React.createElement(OverflowMenuPageShell, {
			title = localization.audience,
			testId = "BuildPage.audience.Page",
			onClose = onClose,
			scrollPerformanceIntervalName = "LuaApp_Build_Audience_Scroll",
			content = React.createElement(AudienceConfigurationContent, {
				universeId = target.universeId,
			}),
		})
	end

	if screenProps.onClose then
		return React.createElement(BuildSheetPage, { pageContent = pageContent })
	end

	return React.createElement(BuildFullscreenPage, { pageContent = pageContent })
end

local function BuildPrivateInvitesPickerScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)

	local callback = React.useCallback(function()
		if screenProps.onClose then
			screenProps.onClose()
		else
			navigation.goBack()
		end
	end, { navigation, screenProps.onClose })

	if target == nil then
		return nil
	end

	return React.createElement(PrivateInvitesPickerContainer, {
		universeId = target.universeId,
		onClose = callback,
		onInvitesSent = callback,
	})
end

local function BuildPlaytestInviteManagementScreen(props)
	local localization = useLocalization({
		pageTitle = LocalizationStrings.PRIVATE_INVITES_PAGE_TITLE,
	})
	local pageTitle = localization.pageTitle
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	local state, setState = React.useState(false)

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })
	local onOpenInvitePicker = React.useCallback(function()
		setState(true)
	end, {})
	local callback = React.useCallback(function()
		setState(false)
	end, {})

	local pageContent
	if target ~= nil then
		pageContent = React.createElement(OverflowMenuPageShell, {
			title = pageTitle,
			testId = "BuildPage.playtestInviteManagement.Page",
			onClose = onClose,
			content = React.createElement(PrivateInvitesManagementContainer, {
				universeId = target.universeId,
				onOpenInvitePicker = onOpenInvitePicker,
			}),
		})
	end

	local page
	if screenProps.onClose then
		page = React.createElement(BuildSheetPage, { pageContent = pageContent })
	else
		page = React.createElement(BuildFullscreenPage, { pageContent = pageContent })
	end

	return React.createElement(React.Fragment, nil, {
		Page = page,
		Picker = if state and target ~= nil
			then React.createElement(PrivateInvitesPickerHost, {
				universeId = target.universeId,
				onClose = callback,
				onInvitesSent = callback,
			})
			else nil,
	})
end

local function BuildTitleDescriptionContent(props)
	local localization = useLocalization({ loading = LocalizationStrings.BUILD_MENU_LOADING })
	local loading = localization.loading
	local gameInfo = GameInfoUtils.useGameInfo(props.target.universeId)

	if not GameInfoUtils.isTitleDescriptionReady(gameInfo) then
		return nil
	end

	local target = getTargetWithGameInfo(props.target, gameInfo, loading)

	if target == nil then
		return nil
	end

	return React.createElement(TitleDescriptionPage, {
		universeId = target.universeId,
		titleText = target.experienceName or loading,
		descriptionText = target.description or "",
		onBack = props.onBack,
		testId = props.testId,
	})
end

local function BuildTitleDescriptionScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("title-description", target)
	end
	local hideBottomBar = useOnScreenKeyboardVisible()

	local pageContent
	if target ~= nil then
		pageContent = React.createElement(BuildTitleDescriptionContent, {
			target = target,
			onBack = resolveSubPageDismiss(navigation, screenProps.onClose), -- inferred equivalent call
			testId = "BuildPage.titleDescription.Page",
		})
	end

	if screenProps.onClose then
		return React.createElement(BuildSheetPage, { pageContent = pageContent })
	end

	return React.createElement(BuildFullscreenPage, {
		hideBottomBar = hideBottomBar,
		pageContent = pageContent,
	})
end

local function BuildVersionTitleDescriptionScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("version-title-description", target)
	end
	local hideBottomBar = useOnScreenKeyboardVisible()

	local pageContent
	if target ~= nil and target.placeId ~= nil then
		pageContent = React.createElement(
			require(BuildExperience.Components.VersionTitleDescriptionPage.VersionTitleDescriptionPageContainer),
			{
				placeId = target.placeId,
				onBack = resolveSubPageDismiss(navigation, screenProps.onClose), -- inferred equivalent call
				testId = "BuildPage.versionTitleDescription.Page",
			}
		)
	end

	if screenProps.onClose then
		return React.createElement(BuildSheetPage, { pageContent = pageContent })
	end

	return React.createElement(BuildFullscreenPage, {
		hideBottomBar = hideBottomBar,
		pageContent = pageContent,
	})
end

local function BuildMediaSelectionScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = BuildNavigationParams.getTarget(navigation)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("media-selection", target)
	end

	local subPageDismiss = resolveSubPageDismiss(navigation, screenProps.onClose) -- inferred equivalent call

	local pageContent
	if target == nil or target.universeId == nil then
		pageContent = nil
	else
		pageContent = React.createElement(MediaSelectionPage, {
			onClose = subPageDismiss,
			universeId = target.universeId,
		})
	end

	if screenProps.onClose then
		return React.createElement(BuildSheetPage, { pageContent = pageContent })
	end

	return React.createElement(BuildFullscreenPage, { pageContent = pageContent })
end

local function BuildStatsScreen(props)
	local localization = useLocalization({ stats = LocalizationStrings.BUILD_MENU_STATS })
	local stats = localization.stats
	local navigation = props.navigation
	local screenProps = props.screenProps or {}
	local target = normalizeTarget(BuildNavigationParams.getTarget(navigation) or screenProps.target)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("stats", target)
	end

	local onClose = React.useCallback(function()
		if screenProps.onClose then
			screenProps.onClose()
		else
			navigation.goBack()
		end
	end, { navigation, screenProps.onClose })

	local onOpenChat = React.useCallback(function(initialPrompt: string)
		if screenProps.onOpenChat ~= nil then
			screenProps.onOpenChat(initialPrompt)
		else
			navigation.navigate(BuildNavigationParams.BUILD_CHAT_SCREEN, {
				target = target,
				initialPrompt = initialPrompt,
			})
		end
	end, { navigation, screenProps.onOpenChat, target })

	local AnalyticsOverview = require(BuildExperience.Components.Analytics.Overview.AnalyticsOverview)
	local pageContent
	if target ~= nil then
		pageContent = React.createElement(OverflowMenuPageShell, {
			title = stats,
			testId = "BuildPage.stats.Page",
			onClose = onClose,
			scrollPerformanceIntervalName = "LuaApp_Build_Stats_Scroll",
			content = React.createElement(AnalyticsOverview, {
				universeId = target.universeId,
				placeId = if FFlagBuildExperienceEventContextTelemetry then target.placeId else nil,
				conversationId = if FFlagBuildExperienceEventContextTelemetry then target.sessionId else nil,
				onOpenChat = onOpenChat,
			}),
		})
	end

	if screenProps.onClose then
		return React.createElement(BuildSheetPage, { pageContent = pageContent })
	end

	return React.createElement(BuildFullscreenPage, { pageContent = pageContent })
end

return {
	Screens = screens,
	SCREEN_BY_PAGE = state,
	BuildPublishScreen = BuildPublishScreen,
	BuildSettingsScreen = BuildSettingsScreen,
	BuildMonetizationScreen = BuildMonetizationScreen,
	BuildStatsScreen = BuildStatsScreen,
	BuildAudienceScreen = BuildAudienceScreen,
	BuildPrivateInvitesPickerScreen = BuildPrivateInvitesPickerScreen,
	BuildPlaytestInviteManagementScreen = BuildPlaytestInviteManagementScreen,
	BuildTitleDescriptionScreen = BuildTitleDescriptionScreen,
	BuildVersionTitleDescriptionScreen = BuildVersionTitleDescriptionScreen,
	BuildMediaSelectionScreen = BuildMediaSelectionScreen,
}