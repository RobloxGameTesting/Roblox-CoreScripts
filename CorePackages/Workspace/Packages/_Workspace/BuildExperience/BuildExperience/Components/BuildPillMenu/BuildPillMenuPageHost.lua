local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local SignalsReact = require(parent.SignalsReact)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceAnalytics = SharedFlags.FFlagBuildExperienceAnalytics
local FFlagMyStatsMediaSelector = SharedFlags.FFlagMyStatsMediaSelector
local View = Foundation.View
local OverlayProvider = Foundation.OverlayProvider
local useOverlay = Foundation.Hooks.useOverlay

local BuildOverflowMenuScreens = require(script.Parent.BuildOverflowMenuScreens)
local FFlagBuildExperiencePageImpressions = require(BuildExperience.Flags.FFlagBuildExperiencePageImpressions)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)
local getCreatorCreditUsageImpressionParameters = require(BuildExperience.Telemetry.getCreatorCreditUsageImpressionParameters)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local PrivateInvitesPickerContainer = require(BuildExperience.Components.PrivateInvitesPicker.PrivateInvitesPickerContainer)

local PrivateInvitesManagementContainer = require(BuildExperience.Components.GameConfigurations.PrivateInvitesManagement.PrivateInvitesManagementContainer)
local OverflowMenuPageShell = require(script.Parent.OverflowMenuPageShell)
local BuildExperienceCompositionStyleSheet = require(BuildExperience.Components.BuildExperienceCompositionStyleSheet)
local CreatorCreditPageContainer = require(BuildExperience.Components.CreatorCreditSheet.CreatorCreditPageContainer)
local SubagentStatus = require(BuildExperience.Components.SubagentStatus)
local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local BuildNavigationParams = require(BuildExperience.utils.BuildNavigationParams)
local useSessionSummary = require(BuildExperience.Chat.useSessionSummary)

local CreatorCreditBalanceChipContainer = require(BuildExperience.Components.CreatorCreditSheet.CreatorCreditBalanceChip.CreatorCreditBalanceChipContainer)

local config = {
	Launcher = "BuildPillMenuLauncher",
	BuildAgents = "BuildPillMenuAgents",
	BuildAgentDetails = "BuildPillMenuAgentDetails",
	BuildCreatorCredit = "BuildPillMenuCreatorCredit",
}

local function findGroup(subagentTaskState, subagentTaskGroupName: string?) -- 1 equivalent call inferred from this helper
	if subagentTaskState == nil or subagentTaskGroupName == nil then
		return nil
	end

	for _, group in subagentTaskState.groups do
		if group.name == subagentTaskGroupName then
			return group
		end
	end

	return nil
end

local function LauncherScreen(p)
	local navigation = p.navigation
	local screenProps = p.screenProps

	React.useEffect(function()
		if screenProps.initialPage ~= nil then
			local entry = BuildOverflowMenuScreens.SCREEN_BY_PAGE[screenProps.initialPage]
			if entry == nil then
				return
			end
			navigation.navigate(entry, { target = screenProps.target })
		elseif screenProps.initialScreen ~= nil then
			navigation.navigate(screenProps.initialScreen, {
				target = screenProps.target,
				dismissOnBack = true,
			})
		end
	end, { navigation, screenProps.initialPage, screenProps.initialScreen, screenProps.target })

	return nil
end

local function BuildAgentsScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps
	local subagentTaskState = screenProps.subagentTaskState
	local localization = useLocalization({ agents = LocalizationStrings.SUBAGENT_STATUS_AGENTS })
	local agents = localization.agents

	local onAgentActivated = React.useCallback(function(p)
		navigation.navigate("BuildPillMenuAgentDetails", {
			target = screenProps.target,
			subagentTaskGroupName = p.name,
		})
	end, { navigation, screenProps.target })

	local content = React.createElement(SubagentStatus.AgentsList, {
		groups = if subagentTaskState ~= nil then subagentTaskState.groups else {},
		onAgentActivated = onAgentActivated,
		testId = "BuildPillMenu.AgentsList",
	})

	return React.createElement(OverflowMenuPageShell, {
		title = agents,
		onClose = screenProps.onClose,
		content = content,
		scrollPerformanceIntervalName = "LuaApp_Build_Agents_Scroll",
		testId = "BuildPillMenu.AgentsPage",
	})
end

local function BuildAgentDetailsScreen(props)
	local navigation = props.navigation
	local screenProps = props.screenProps
	local subagentTaskState = BuildNavigationParams.getSubagentTaskState(navigation) or screenProps.subagentTaskState
	local subagentTaskGroupName = BuildNavigationParams.getSubagentTaskGroupName(navigation)
	local group = findGroup(subagentTaskState, subagentTaskGroupName) -- inferred equivalent call
	local localization = useLocalization({ agents = LocalizationStrings.SUBAGENT_STATUS_AGENTS })
	local agents = localization.agents

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local content
	if group ~= nil then
		content = React.createElement(SubagentStatus.AgentDetailsList, {
			group = group,
			testId = "BuildPillMenu.AgentDetailsList",
		})
	else
		content = React.createElement(View, { tag = "size-full" })
	end

	return React.createElement(OverflowMenuPageShell, {
		title = subagentTaskGroupName or agents,
		onClose = onClose,
		content = content,
		scrollPerformanceIntervalName = "LuaApp_Build_AgentDetails_Scroll",
		testId = "BuildPillMenu.AgentDetailsPage",
	})
end

local function BuildCreatorCreditScreen(props)
	local screenProps = props.screenProps
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression(
			"creator-credit-ai-usage",
			screenProps.target,
			nil,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then getCreatorCreditUsageImpressionParameters(screenProps.usageEntryContext) else nil
		)
	end

	local localization = useLocalization({
		pageTitle = LocalizationStrings.CREATOR_CREDIT_PAGE_TITLE,
	})
	local pageTitle = localization.pageTitle

	local onClose = React.useCallback(function()
		screenProps.onClose()
	end, { screenProps.onClose })

	local content = React.createElement(CreatorCreditPageContainer, nil)

	return React.createElement(OverflowMenuPageShell, {
		title = pageTitle,
		onClose = onClose,
		content = content,
		headerTrailing = React.createElement(CreatorCreditBalanceChipContainer),
		scrollPerformanceIntervalName = "LuaApp_Build_CreatorCredit_Scroll",
		testId = "BuildPillMenu.CreatorCreditPage",
	})
end

local list = {
	{
		BuildPillMenuLauncher = { screen = LauncherScreen },
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildPublish] = {
			screen = BuildOverflowMenuScreens.BuildPublishScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildSettings] = {
			screen = BuildOverflowMenuScreens.BuildSettingsScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildAudience] = {
			screen = BuildOverflowMenuScreens.BuildAudienceScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildPrivateInvitesPicker] = {
			screen = BuildOverflowMenuScreens.BuildPrivateInvitesPickerScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildPlaytestInviteManagement] = {
			screen = BuildOverflowMenuScreens.BuildPlaytestInviteManagementScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildTitleDescription] = {
			screen = BuildOverflowMenuScreens.BuildTitleDescriptionScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildVersionTitleDescription] = {
			screen = BuildOverflowMenuScreens.BuildVersionTitleDescriptionScreen,
		},
	},
	{
		BuildPillMenuAgents = { screen = BuildAgentsScreen },
	},
	{
		BuildPillMenuAgentDetails = { screen = BuildAgentDetailsScreen },
	},
	{
		BuildPillMenuCreatorCredit = { screen = BuildCreatorCreditScreen },
	},
}
if FFlagBuildExperienceMonetizationNativeUI then
	table.insert(list, {
		[BuildOverflowMenuScreens.Screens.BuildMonetization] = {
			screen = BuildOverflowMenuScreens.BuildMonetizationScreen,
		},
	})
end
if FFlagBuildExperienceAnalytics then
	table.insert(list, {
		[BuildOverflowMenuScreens.Screens.BuildStats] = {
			screen = BuildOverflowMenuScreens.BuildStatsScreen,
		},
	})
end
if FFlagMyStatsMediaSelector then
	table.insert(list, {
		[BuildOverflowMenuScreens.Screens.BuildMediaSelection] = {
			screen = BuildOverflowMenuScreens.BuildMediaSelectionScreen,
		},
	})
end

local appContainer = RoactNavigation.createAppContainer(RoactNavigation.createRobloxStackNavigator(list, {
	initialRouteName = "BuildPillMenuLauncher",
}))

local function getOverlayScreenGui(screenGui) -- 1 equivalent call inferred from this helper
	if screenGui:IsA("ScreenGui") then
		return screenGui
	end

	return screenGui:FindFirstAncestorOfClass("ScreenGui")
end

local function getInitialPage(activePage) -- 1 equivalent call inferred from this helper
	return if activePage ~= nil and activePage.type == "overflow" then activePage.page else nil
end

local function getInitialScreen(p) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return nil
	end
	if p.type == "agents" then
		return "BuildPillMenuAgents"
	elseif p.type == "invitePicker" then
		return BuildOverflowMenuScreens.Screens.BuildPrivateInvitesPicker
	elseif p.type == "creator-credit" then
		return "BuildPillMenuCreatorCredit"
	elseif p.type == "screen" then
		return p.screen
	end
	return nil
end

local function getScreenTarget(activePage) -- 1 equivalent call inferred from this helper
	return if activePage ~= nil and activePage.type == "screen" then activePage.target else nil
end

local function getUsageEntryContext(activePage) -- 1 equivalent call inferred from this helper
	return if activePage ~= nil and activePage.type == "creator-credit" then activePage.entryContext else nil
end

local function BuildPillMenuPageHost(props)
	local localization = useLocalization({
		privateInvitesPageTitle = LocalizationStrings.PRIVATE_INVITES_PAGE_TITLE,
	})
	local privateInvitesPageTitle = localization.privateInvitesPageTitle
	local overlay = useOverlay()
	local gui, setGui = React.useState(nil)
	local activePage = props.activePage
	local initialPage = getInitialPage(activePage) -- inferred equivalent call
	local propsActivePage = props.activePage
	local initialScreen
	if propsActivePage == nil then
		initialScreen = getInitialScreen(nil) -- inferred equivalent call
	elseif propsActivePage.type == "agents" then
		initialScreen = config.BuildAgents
	elseif propsActivePage.type == "invitePicker" then
		initialScreen = BuildOverflowMenuScreens.Screens.BuildPrivateInvitesPicker
	elseif propsActivePage.type == "creator-credit" then
		initialScreen = config.BuildCreatorCredit
	elseif propsActivePage.type == "screen" then
		initialScreen = propsActivePage.screen
	else
		initialScreen = getInitialScreen(nil) -- inferred equivalent call
	end

	local screenTarget = getScreenTarget(props.activePage) -- inferred equivalent call
	local signalState
	if FFlagBuildExperienceModelPicker then
		signalState = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)
	end
	local session = React.useMemo(function()
		return CreatorAgentChat.getCreatorAgentChatStore().getSessionForProject(
			props.target.universeId,
			props.target.placeId,
			props.target.sessionId
		)
	end, { props.target.universeId, props.target.placeId, props.target.sessionId, signalState })
	local subagentTaskState = useSessionSummary(session).subagentTaskState
	local overlayScreenGui = if overlay ~= nil then getOverlayScreenGui(overlay) else nil -- inferred equivalent call
	local v
	if overlayScreenGui ~= nil and overlayScreenGui.Parent ~= nil then
		v = overlayScreenGui.Parent
	else
		v = overlay
	end

	local displayOrder = if overlayScreenGui ~= nil then overlayScreenGui.DisplayOrder else 0

	React.useEffect(function()
		if props.activePage == nil then
			setGui(nil)
		end
	end, { props.activePage })

	if props.activePage == nil or overlay == nil then
		return nil
	end

	local page
	if props.activePage.type == "invitePicker" then
		page = React.createElement(PrivateInvitesPickerContainer, {
			universeId = props.target.universeId,
			onClose = props.onClose,
			onInvitesSent = props.onInvitesSent or props.onClose,
		})
	elseif props.activePage.type == "playtestManagement" then
		page = React.createElement(
			View,
			{ ZIndex = 10, tag = "size-full bg-surface-0", testId = "build-pill-menu-playtest-management" },
			{
				Content = React.createElement(
					View,
					{ tag = "size-full margin-top-large" },
					{
						Management = React.createElement(OverflowMenuPageShell, {
							title = privateInvitesPageTitle,
							testId = "BuildPillMenu.playtestInviteManagement.Page",
							onClose = props.onClose,
							content = React.createElement(PrivateInvitesManagementContainer, {
								universeId = props.target.universeId,
								onOpenInvitePicker = props.onOpenInvitePicker or props.onClose,
							}),
						}),
					}
				),
			}
		)
	else
		page = React.createElement(
			View,
			{ ZIndex = 10, tag = "size-full bg-surface-0", testId = "build-pill-menu-page-view" },
			{
				Content = React.createElement(
					View,
					{ tag = "size-full margin-top-large" },
					{
						Navigator = React.createElement(appContainer, {
							screenProps = {
								initialPage = initialPage,
								initialScreen = initialScreen,
								target = screenTarget or props.target,
								subagentTaskState = subagentTaskState,
								onClose = props.onClose,
								onOpenChat = props.onOpenChat,
								showPreviewButton = false,
								isPillMenu = true,
								usageEntryContext = if FFlagBuildExperienceAdsAndRobuxTelemetry
									then getUsageEntryContext(props.activePage) -- inferred equivalent call
									else nil,
							},
						}),
					}
				),
			}
		)
	end

	return ReactRoblox.createPortal(
		React.createElement("ScreenGui", {
			ClipToDeviceSafeArea = false,
			DisplayOrder = displayOrder,
			IgnoreGuiInset = true,
			Name = "BuildExperiencePillMenuPage",
			ref = setGui,
			ScreenInsets = Enum.ScreenInsets.None,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			CompositionStyleSheet = React.createElement(BuildExperienceCompositionStyleSheet),

			Page = if gui ~= nil
				then React.createElement(OverlayProvider, { gui = gui }, { Page = page })
				elseif FFlagBuildExperiencePageImpressions or props.activePage.type == "invitePicker" then nil
				else page,
		}),
		v
	)
end

return React.memo(BuildPillMenuPageHost)