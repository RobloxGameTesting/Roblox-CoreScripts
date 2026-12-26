local CoreGui = game:GetService("CoreGui")
local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local Loading = Foundation.Loading
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local useTokens = Foundation.Hooks.useTokens
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local VisibilityControl = require(parent.AppNavBar).VisibilityControl
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useCloseWithBackButton = require(parent.AppBlox).useCloseWithBackButton
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local AppPageShell = require(parent.AppPageShell)
local Page = AppPageShell.Page
local Signal = require(parent.AppCommonLib).Signal

local useCreateClientBindingSduiContext = require(SduiSharedUtilities.useCreateClientBindingSduiContext)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local UiStatus = SduiIntegrationTypes.UiStatus
local SduiPageErrorState = require(SduiSharedUtilities.SduiPageErrorState)
local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local useLocalAnalyticsData = require(SduiSharedUtilities.hooks.useLocalAnalyticsData)
local useStatefulRef = require(SduiSharedUtilities.hooks.useStatefulRef)
local useComponentConfig = require(SduiSharedUtilities.hooks.useComponentConfig)
local useUiStatus = require(SduiSharedUtilities.hooks.useUiStatus)
local useDataUpdatedTimestamp = require(SduiSharedUtilities.hooks.useDataUpdatedTimestamp)
local useSduiPageContent = require(SduiSharedUtilities.hooks.useSduiPageContent)
local SduiListPage = require(SduiSharedUtilities.SduiListPage)
local useEntrySurfacing = require(SduiSharedUtilities.hooks.useEntrySurfacing)
local usePageEntrySnackbar = require(SduiSharedUtilities.usePageEntrySnackbar)

local FFlagAppPageShellScrollToTopFocus = require(parent.SharedFlags).FFlagAppPageShellScrollToTopFocus
local FFlagAppPageShellScrollTelemetry = require(parent.SharedFlags).FFlagAppPageShellScrollTelemetry
local FFlagSduiPageListContent = require(parent.SharedFlags).FFlagSduiPageListContent
local FFlagSduiImageShare = require(parent.SharedFlags).FFlagSduiImageShare
local PageEntryImageShare = require(SduiSharedUtilities.ImageShare.PageEntryImageShare)

local function SduiPageWrapperEntryPoint(props, p)
	local appPage = props.appPage
	local configKey = props.configKey or appPage
	local debugName = `SduiPageWrapperEntryPoint-{configKey}`
	local tokens = useTokens()
	local dispatch = useDispatch()

	local componentConfig = useComponentConfig(configKey, props.stickyIdentifier)

	local uiStatus = useUiStatus(configKey)
	local isLoading = uiStatus == UiStatus.Loading
	local isError = uiStatus == UiStatus.Error

	local localAnalyticsData = useLocalAnalyticsData(configKey, appPage, props.additionalAnalyticsData)
	local signal = React.useMemo(function()
		return Signal.new()
	end, {})
	local refresh = props.refresh
	local callback = React.useCallback(function()
		signal:fire()
		if refresh then
			return refresh()
		end
		return nil
	end, { signal, refresh })

	local _, v = useStatefulRef(p)

	local callback2 = React.useCallback(function()
		if props.onCloseActivated then
			props.onCloseActivated()
		elseif FFlagSignalsNavP3Dispatch then
			navigationCommands.back()
		else
			dispatch(navigateBack())
		end
	end, { dispatch, props.onCloseActivated })

	local _, v2 = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior(v)
	local ref = useCloseWithBackButton(
		v2,
		if FFlagAppPageShellScrollToTopFocus and props.handleBackButton == false then nil else callback2
	)

	local pageEntrySnackbar = usePageEntrySnackbar(configKey)

	local state, ref2 = React.useState(nil)
	local dataUpdatedTimestamp = useDataUpdatedTimestamp(configKey, props.contentIdentifier)
	local sduiContext = useCreateClientBindingSduiContext(
		appPage,
		state,
		nil,
		dataUpdatedTimestamp,
		configKey,
		nil,
		props.routeName,
		props.scrollAway,
		props.videoPlaybackContext
	)

	local listContent
	if FFlagSduiPageListContent then
		local entrySurfacing = useEntrySurfacing(configKey, props.contentIdentifier, "fullPage")
		listContent = entrySurfacing and entrySurfacing.listContent
	end

	local contentConfig = useSduiPageContent({
		configKey = configKey,
		contentIdentifier = props.contentIdentifier,
		contentMode = props.contentMode,
		sduiContext = sduiContext,
		localAnalyticsData = localAnalyticsData,
		debugName = debugName,
		pageTimer = props.pageTimer,
		refreshSignal = signal,
		defaultFocusRef = if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
	})

	local localStickyHeaderSlot = props.localStickyHeaderSlot
	local stickyHeaderSlot = React.useMemo(
		function()
			local element
			if props.stickyIdentifier ~= nil and componentConfig ~= nil then
				local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)
				element = React.createElement(sduiComponentWrapper, {
					debugName = `{debugName}-sticky`,
					componentConfig = componentConfig,
					sduiContext = sduiContext,
					localAnalyticsData = localAnalyticsData,
				})
			end

			if localStickyHeaderSlot == nil and element == nil then
				return nil
			end

			local result = {}
			if localStickyHeaderSlot ~= nil then
				for _, v in localStickyHeaderSlot do
					table.insert(result, v)
				end
			end
			if element ~= nil then
				table.insert(result, element)
			end
			return result
		end,
		{
			props.stickyIdentifier,
			componentConfig,
			sduiContext,
			localAnalyticsData,
			debugName,
			localStickyHeaderSlot,
		}
	)

	local slot
	if isLoading then
		slot = props.loadingSlot or React.createElement(
			Foundation.View,
			{ tag = "size-full", ZIndex = 2 },
			React.createElement(Loading, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			})
		)
	elseif isError then
		slot = props.errorSlot or React.createElement(SduiPageErrorState, { refresh = props.refresh })
	end

	local hasKey = stickyHeaderSlot ~= nil and next(stickyHeaderSlot) ~= nil
	local feedTopMargin = props.feedTopMargin
	local stickyTopPadding = if hasKey then props.stickyTopPadding or feedTopMargin else nil
	local contentTopPadding = if hasKey then props.stickyBottomPadding else feedTopMargin

	local scrollAway = props.scrollAway
	local pageTopPadding = props.pageTopPadding
	local chrome = React.useMemo(function()
		local height = pageTopPadding or 0
		if height <= 0 then
			return nil
		end
		local liveHeightBinding = if scrollAway then scrollAway.headerHeightBinding else nil
		if liveHeightBinding == nil and scrollAway and scrollAway.scrollAwayHeight then
			local scrollAwayHeight = scrollAway.scrollAwayHeight
			liveHeightBinding = VisibilityControl.getHeaderBinding():map(function(value: number)
				return value * scrollAwayHeight
			end)
		end
		return {
			height = height,
			scrollAwayHeight = if scrollAway then scrollAway.scrollAwayHeight else nil,
			liveHeightBinding = liveHeightBinding,
		}
	end, { pageTopPadding, scrollAway })

	local pageProps = {
		contentConfig = contentConfig,
		stickyHeaderSlot = stickyHeaderSlot,
		composition = props.composition,
		chrome = chrome,
		stickyBackgroundStyle = props.stickyBackgroundStyle or props.backgroundStyle,
		onScrollToEnd = props.onScrollToEnd,
		onScrollToEndThreshold = props.onScrollToEndThreshold,
		onRefresh = if refresh then callback else nil,
		appEventName = appPage,
		contentTopPadding = contentTopPadding,
		stickyTopPadding = stickyTopPadding,
		scrollPerformanceIntervalName =
			if FFlagAppPageShellScrollTelemetry then props.scrollPerformanceIntervalName else nil,
	}

	local content
	if FFlagSduiPageListContent then
		content = React.createElement(SduiListPage, {
			pageProps = pageProps,
			listContent = listContent,
			configKey = configKey,
			contentIdentifier = props.contentIdentifier,

			sduiContext = sduiContext,
			localAnalyticsData = localAnalyticsData,
			refreshSignal = signal,
			defaultFocusRef = if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
		})
	else
		content = React.createElement(Page, pageProps)
	end

	local pageBody = React.createElement("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ref = ref2,
	}, {
		UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		Content = content,
		StateOverlay = slot,
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = if props.backgroundStyle then props.backgroundStyle.Transparency else 0,
		BackgroundColor3 =
			if props.backgroundStyle then props.backgroundStyle.Color3 else tokens.Color.Surface.Surface_0.Color3,
		ref = ref,
		ClipsDescendants = true,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		PageBody = pageBody,
		PageEntryImageShare = if FFlagSduiImageShare
			then React.createElement(PageEntryImageShare, {
				configKey = configKey,
				appPage = appPage,
			})
			else nil,

		SnackbarPortal = if pageEntrySnackbar and pageEntrySnackbar.snackbarConfig
			then ReactRoblox.createPortal({
				SduiSnackbarScreenGui = React.createElement("ScreenGui", {
					DisplayOrder = props.snackbarPortalLayoutOrder,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					IgnoreGuiInset = true,
				}, {
					Snackbar = React.createElement(Snackbar_DEPRECATED, {
						title = pageEntrySnackbar.snackbarConfig.title,
						icon = pageEntrySnackbar.snackbarConfig.icon,
						Position = UDim2.new(0.5, 0, 1, -tokens.Padding.XLarge),
						AnchorPoint = Vector2.new(0.5, 1),
						AutomaticSize = Enum.AutomaticSize.XY,
						onClose = pageEntrySnackbar.onDismiss,
					}),
				}),
			}, CoreGui)
			else nil,
	})
end

return React.memo(React.forwardRef(SduiPageWrapperEntryPoint))