local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local CompositionTags = require(parent.AppComposition).CompositionTags
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader
local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local constants = require(Groups.Common.constants)

local FFlagGroupSduiPublishContainerWidth = require(parent.SharedFlags).FFlagGroupSduiPublishContainerWidth
local FFlagSduiGroupTelemetryHandlers = require(parent.SharedFlags).FFlagSduiGroupTelemetryHandlers

local GroupPageContentLoading =
	if FFlagEnableGroupHeader then require(Groups.Components.GroupPageFrame.GroupPageContentLoading) else nil

local GroupPageFrameContext = if FFlagEnableGroupHeader then require(Groups.Contexts.GroupPageFrameContext) else nil

local GroupPageFrameSelectionScroll =
	if FFlagEnableGroupHeader then require(Groups.Components.GroupPageFrame.GroupPageFrameSelectionScroll) else nil

local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local getCommunityEnterFrom = require(Groups.Analytics.getCommunityEnterFrom)
local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local fetchGroupSduiPage = require(Groups.Common.fetchGroupSduiPage)
local registerOverviewPaneActions = require(Groups.Common.registerOverviewPaneActions)
local sidebarChangeCounts = require(Groups.Common.sidebarChangeCounts)

local v = FFlagEnableGroupOverviewPane and FFlagEnableGroupSidebarSdui
local refreshSduiPage = if v then require(Groups.Common.refreshSduiPage) else nil
local fetchSduiPageOnMount = if v then require(Groups.Common.fetchSduiPageOnMount) else nil
local dataStatus = require(parent.DataHydration).DataHydrationTypes.DataStatus
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useOnChange = require(Groups.Hooks.useOnChange)
local signal = if v then Signals.createSignal(0) else nil

local View = Foundation.View
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiPageNavigationHeader = SduiSharedUtilities.SduiPageNavigationHeader
local SduiPageAnalytics = SduiSharedUtilities.SduiPageAnalytics
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local UiStatus = SduiSharedUtilities.UiStatus
local useComponentConfig = SduiSharedUtilities.useComponentConfig
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local usePublishContainerWidth = SduiSharedUtilities.usePublishContainerWidth
local useUiStatus = SduiSharedUtilities.useUiStatus

local function createPageTimer(config, page: string)
	local loadTimerWithSurfaceLoadTime = SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(
		config.configKey,
		{
			eventName = "GroupOverviewPane_SurfaceLoadTime",
			metadata = { page = page },
		},
		function(p)
			local clone = table.clone(p)
			clone.pageKey = config.surfaceKey
			SduiPageAnalytics.sendLoadTimerEvent(clone)
		end
	)
	loadTimerWithSurfaceLoadTime.start(page)
	return loadTimerWithSurfaceLoadTime
end

local function useGroupTelemetryAnalyticsData(source: string?, config)
	local groupPageFrame = if FFlagEnableGroupHeader then React.useContext(GroupPageFrameContext) else nil
	local guid = React.useMemo(function()
		return game:GetService("HttpService"):GenerateGUID(false)
	end, { config })
	local sessionId = if groupPageFrame and groupPageFrame.sessionId then groupPageFrame.sessionId else guid
	local tab = if groupPageFrame then groupPageFrame.locationTab else constants.OVERVIEW_LOCATION_TAB

	local communityEnterFrom = getCommunityEnterFrom(if groupPageFrame then groupPageFrame.enterFrom else source)
	return React.useMemo(function()
		return {
			source = source,
			channel = "communityOverview",
			groupId = tonumber(config.groupId),
			sessionId = sessionId,
			locationTab = tab,
			pageRoute = `/{tab}`,
			groupEventContext = "groupHomepage",
			enterFrom = communityEnterFrom,
		}
	end, { source, config, sessionId, tab, communityEnterFrom })
end

local function useFinishPageTimerWhenEmpty(configKey: string, pageTimer)
	local uiStatus = useUiStatus(configKey)
	local hasComponentConfig = useComponentConfig(configKey, nil) ~= nil
	local flag = uiStatus == UiStatus.Resolved and not hasComponentConfig

	React.useEffect(function()
		if flag then
			pageTimer.logComponentReady()
		end
	end, { pageTimer, flag })
end

local function ContainerWidthFrame(props)
	local ref = usePublishContainerWidth(props.configKey)
	return React.createElement("Frame", {
		Size = if FFlagEnableGroupHeader and props.isAutoHeight then UDim2.fromScale(1, 0) else UDim2.fromScale(1, 1),
		AutomaticSize = if FFlagEnableGroupHeader and props.isAutoHeight then Enum.AutomaticSize.Y else nil,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ref = ref,
	}, props.children)
end

local function GroupOverviewPaneContent(props)
	local config = props.config
	local routeName = Navigation.useRouteName()
	usePageScopeRef(config.configKey)
	local pageTimer = React.useMemo(function()
		return createPageTimer(config, "mount")
	end, { config })

	local state, setState = React.useState(nil)
	local pageTimer2 = state or pageTimer

	local getWebViewReturnCount = if v then useGroupsWrapperContext().getWebViewReturnCount or signal else nil

	React.useEffect(function()
		registerOverviewPaneActions()
		if v then
			fetchSduiPageOnMount(config, pageTimer, constants.OVERVIEW_STALE_TIME_SEC, getWebViewReturnCount)
		else
			fetchGroupSduiPage(config, pageTimer, nil, constants.OVERVIEW_STALE_TIME_SEC)
		end
	end, { config, pageTimer, if v then getWebViewReturnCount else nil })

	local refresh = React.useCallback(function()
		local pageTimer = createPageTimer(config, "refresh")
		setState(pageTimer)
		if v then
			sidebarChangeCounts.fetchCounted(config, pageTimer, true, nil, getWebViewReturnCount)
		else
			fetchGroupSduiPage(config, pageTimer, true)
		end
	end, { config, if v then getWebViewReturnCount else nil })

	local v2 = false
	if FFlagEnableGroupHeader then
		local state2, setState2 = React.useState(false)
		v2 = state2
		React.useEffect(function()
			local data = SduiSharedUtilities.getSduiApiStore().getData(config.configKey)

			local flag = false
			return Signals.createEffect(function(p)
				local status = data.status(p)
				if status == dataStatus.Ready then
					local data2 = data.data(p)
					flag = type(data2) ~= "table" or next(data2) == nil
				end
				setState2(status == dataStatus.Failed and flag)
			end)
		end, { config })
	end

	if v then
		local callback = React.useCallback(function()
			return refreshSduiPage(config, false, nil, nil, getWebViewReturnCount)
		end, { config, getWebViewReturnCount })
		React.useEffect(function()
			return sidebarChangeCounts.answerMembershipChanges(config.configKey, callback)
		end, { config, callback })

		local callback2 = React.useCallback(function()
			refreshSduiPage(config, true, nil, nil, getWebViewReturnCount)
		end, { config, getWebViewReturnCount })
		local signalState = SignalsReact.useSignalState(getWebViewReturnCount)
		useOnChange(signalState, callback2)
	end

	useFinishPageTimerWhenEmpty(config.configKey, pageTimer2)

	local result = React.useMemo(function()
		return { source = props.source, channel = "communityOverview" }
	end, { props.source })

	local additionalAnalyticsData
	if FFlagSduiGroupTelemetryHandlers then
		additionalAnalyticsData = useGroupTelemetryAnalyticsData(props.source, config)
	end

	if FFlagEnableGroupHeader then
		local groupPageFrame = React.useContext(GroupPageFrameContext)
		assert(groupPageFrame, "The Overview pane requires its community's page frame")
		local selectionScroll = React.createElement(GroupPageFrameSelectionScroll, {
			configKey = config.configKey,
			scrollingFrameRef = groupPageFrame.scrollingFrameRef,
		})
		local page = React.createElement(SduiPageEntryPoint, {
			appPage = AppPage.Groups,
			routeName = routeName,
			configKey = config.configKey,
			pageTimer = pageTimer2,
			includeNavigationHeaderBar = false,
			onCloseActivated = groupPageFrame.onCloseActivated,
			refresh = function()
				refresh()
				groupPageFrame.retryFailedHeader()
			end,
			disableRootPadding = true,
			contentTag = constants.OVERVIEW_UNDER_HEADER_CONTENT_TAG,
			scrollingFrameRef = groupPageFrame.scrollingFrameRef,
			clipsDescendantsOverride = false,
			additionalAnalyticsData = additionalAnalyticsData or result,
			loadingSlot = React.createElement(GroupPageContentLoading),
			errorSlot = if v2
				then React.createElement(View, {
					tag = "size-full-0 auto-y",
					testId = "GroupOverviewPane.EmptyPage",
				})
				else nil,
		})

		if not FFlagGroupSduiPublishContainerWidth then
			return React.createElement(React.Fragment, nil, {
				Page = page,
				SelectionScroll = selectionScroll,
			})
		end
		return React.createElement(ContainerWidthFrame, {
			configKey = config.configKey,
			isAutoHeight = true,
		}, {
			Page = page,
			SelectionScroll = selectionScroll,
		})
	end

	local page = React.createElement(SduiPageEntryPoint, {
		appPage = AppPage.Groups,
		routeName = routeName,
		configKey = config.configKey,
		pageTimer = pageTimer2,
		includeNavigationHeaderBar = props.includeNavigationHeaderBar,
		onCloseActivated = props.onCloseActivated,
		refresh = refresh,
		disableRootPadding = true,
		additionalAnalyticsData = additionalAnalyticsData or result,
	})
	if not FFlagGroupSduiPublishContainerWidth then
		return page
	end

	return React.createElement(ContainerWidthFrame, { configKey = config.configKey }, {
		Page = page,
	})
end

local function GroupOverviewPaneEmpty(props)
	return React.createElement(
		View,
		{ testId = "GroupOverviewPane.Empty", tag = "col size-full" },
		{
			Header = if props.onBackActivated
				then React.createElement(SduiPageNavigationHeader, {
					contentTag = CompositionTags.ContentRegion.Header,
					layoutOrder = 1,
					navButtonType = "back",
					closeCallback = props.onBackActivated,
				})
				else nil,
		}
	)
end

local function GroupOverviewPane(props)
	local navigation = props.navigation
	local v = if props.groupId ~= nil
		then props.groupId
		elseif navigation then navigation.getParam("groupId", nil)
		else nil

	local source
	if props.source ~= nil then
		source = props.source
	elseif navigation then
		source = navigation.getParam("source", nil)
	end

	local goBack = if navigation then navigation.goBack else nil

	local groupsWrapperContext = useGroupsWrapperContext()
	local groupSduiPageConfig = React.useMemo(function()
		return getGroupSduiPageConfig.getGroupSduiPageConfig("overview", groupsWrapperContext.userId, v)
	end, { groupsWrapperContext.userId, v })

	return React.createElement(View, {
		testId = "GroupOverviewPane",

		tag = FFlagEnableGroupHeader and "size-full-0 auto-y" or "size-full clip bg-surface-0",
	}, {
		Content = if groupSduiPageConfig
			then React.createElement(GroupOverviewPaneContent, {
				key = groupSduiPageConfig.configKey,
				config = groupSduiPageConfig,
				includeNavigationHeaderBar = navigation ~= nil,
				onCloseActivated = goBack,
				source = source,
			})
			else React.createElement(GroupOverviewPaneEmpty, { onBackActivated = goBack }),
	})
end

return React.memo(GroupOverviewPane)