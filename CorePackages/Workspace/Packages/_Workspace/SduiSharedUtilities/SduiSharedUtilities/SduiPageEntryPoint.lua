local CoreGui = game:GetService("CoreGui")
local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local ReactRoblox = require(parent.ReactRoblox)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Loading = Foundation.Loading
local useTokens = Foundation.Hooks.useTokens
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useCloseWithBackButton = require(parent.AppBlox).useCloseWithBackButton
local SignalsReact = require(parent.SignalsReact)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local CompositionTags = require(parent.AppComposition).CompositionTags

local getSduiApiStore = require(SduiSharedUtilities.getSduiApiStore)
local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local SduiPageNavigationHeader = require(SduiSharedUtilities.SduiPageNavigationHeader)
local useCreateClientBindingSduiContext = require(SduiSharedUtilities.useCreateClientBindingSduiContext)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local NavButtonType = SduiIntegrationTypes.NavButtonType
local SduiPageErrorState = require(SduiSharedUtilities.SduiPageErrorState)
local usePageEntrySnackbar = require(SduiSharedUtilities.usePageEntrySnackbar)
local useComponentLifecycleTiming = require(SduiSharedUtilities.hooks.useComponentLifecycleTiming)
local useLocalAnalyticsData = require(SduiSharedUtilities.hooks.useLocalAnalyticsData)
local useStatefulRef = require(SduiSharedUtilities.hooks.useStatefulRef)
local useComponentConfig = require(SduiSharedUtilities.hooks.useComponentConfig)
local useUiStatus = require(SduiSharedUtilities.hooks.useUiStatus)
local useDataUpdatedTimestamp = require(SduiSharedUtilities.hooks.useDataUpdatedTimestamp)
local UiStatus = require(SduiSharedUtilities.SduiIntegrationTypes).UiStatus
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local FFlagLuaAppSduiPageEntryPointSnackbar = require(parent.SharedFlags).FFlagLuaAppSduiPageEntryPointSnackbar
local FFlagSduiPageEntrySnackbarStyleLink = require(parent.SharedFlags).FFlagSduiPageEntrySnackbarStyleLink
local FFlagSduiPageEntryUseSharedHooks = require(parent.SharedFlags).FFlagSduiPageEntryUseSharedHooks
local FFlagLuaAppMediaGalleryGamepadSupport = require(parent.SharedFlags).FFlagLuaAppMediaGalleryGamepadSupport
local FFlagSduiVerticalFeedScrollTelemetry = require(parent.SharedFlags).FFlagSduiVerticalFeedScrollTelemetry
local FFlagSduiImageShare = require(parent.SharedFlags).FFlagSduiImageShare
local PageEntryImageShare = require(SduiSharedUtilities.ImageShare.PageEntryImageShare)

local function SduiPageEntryPoint(props, p)
	local appPage = props.appPage
	local configKey = props.configKey or appPage
	local debugName = `SduiPageEntryPoint-{configKey}`
	local pageTimer = props.pageTimer

	local tokens = useTokens()
	local dispatch = useDispatch()

	local componentConfig

	if FFlagSduiPageEntryUseSharedHooks then
		componentConfig = useComponentConfig(configKey, props.identifier)
	else
		local callback = React.useCallback(function(p)
			return getSduiApiStore().getRootConfig(configKey, p, props.identifier)
		end, { configKey, props.identifier })
		componentConfig = SignalsReact.useSignalState(callback)
	end

	local callback = React.useCallback(function(p)
		return getSduiApiStore().getTitle(configKey, p)
	end, { configKey })
	local title = SignalsReact.useSignalState(callback) or props.pageTitle

	local uiStatus = useUiStatus(configKey)
	local isLoading = uiStatus == UiStatus.Loading
	local isError = uiStatus == UiStatus.Error

	local flag = props.resolvedSlot ~= nil and not isLoading and not isError
	if FFlagSduiPageEntryUseSharedHooks then
		useComponentLifecycleTiming(pageTimer, typeof(componentConfig) == "table" or flag)
	else
		React.useEffect(function()
			if pageTimer then
				pageTimer.logComponentMounted()
			end
		end, { pageTimer })

		React.useEffect(
			function()
				if pageTimer and (componentConfig or flag) then
					pageTimer.logComponentReady()
				end
			end,
			{
				pageTimer,
				componentConfig,
				flag,
			}
		)
	end

	local localAnalyticsData = if FFlagSduiPageEntryUseSharedHooks
		then useLocalAnalyticsData(configKey, appPage, props.additionalAnalyticsData)
		else React.useMemo(function()
			return {
				configKey = configKey,
				appPage = appPage,
			}
		end, { configKey, appPage })
	local current, v

	if FFlagSduiPageEntryUseSharedHooks then
		current, v = useStatefulRef(p)
	else
		current, v = React.useState(nil)
		local ref = React.useRef(current)
		ref.current = current
	end

	local closeCallback = React.useCallback(function()
		if props.onCloseActivated then
			props.onCloseActivated()
		elseif FFlagSignalsNavP3Dispatch then
			navigationCommands.back()
		else
			dispatch(navigateBack())
		end
	end, { dispatch, props.onCloseActivated })

	local _, v2 = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior(v)
	local ref = useCloseWithBackButton(v2, closeCallback)

	local pageEntrySnackbar = if FFlagLuaAppSduiPageEntryPointSnackbar then usePageEntrySnackbar(configKey) else nil
	local styleSheet = if FFlagSduiPageEntrySnackbarStyleLink then Foundation.Hooks.useStyleSheet() else nil

	local dataUpdatedTimestamp = useDataUpdatedTimestamp(configKey, props.identifier)

	local state, ref2 = React.useState(nil)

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

	local flag2 = current == nil

	local element = React.useMemo(
		function()
			if componentConfig == nil then
				return nil
			end

			local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)
			return React.createElement(sduiComponentWrapper, {
				debugName = debugName,
				componentConfig = componentConfig,
				sduiContext = sduiContext,
				localAnalyticsData = localAnalyticsData,
				extraLocalProps = {
					pageBottomPadding = props.pageBottomPadding,
					feedTopMargin = props.feedTopMargin,
					scrollingFrameRef = props.scrollingFrameRef,
					scrollToSelectionRevealOnly =
						if FFlagLuaAppMediaGalleryGamepadSupport then props.scrollToSelectionRevealOnly else nil,

					onScrollDirectionChanged = props.onScrollDirectionChanged,
					defaultContentTag = props.contentTag,
					defaultStickyContentTag = props.stickyContentTag,
					scrollPerformanceIntervalName =
						if FFlagSduiVerticalFeedScrollTelemetry then props.scrollPerformanceIntervalName else nil,

					backgroundStyle = props.feedBackgroundStyle,
				},
			})
		end,
		{
			componentConfig,
			debugName,
			sduiContext,
			localAnalyticsData,
			props.contentTag,
			props.stickyContentTag,
			props.pageBottomPadding,
			props.feedTopMargin,
			props.scrollingFrameRef,
			if FFlagLuaAppMediaGalleryGamepadSupport then props.scrollToSelectionRevealOnly else nil,
			props.onScrollDirectionChanged,
			if FFlagSduiVerticalFeedScrollTelemetry then props.scrollPerformanceIntervalName else nil,
			props.feedBackgroundStyle,
		}
	)

	local hasScrollingFrameRef = props.scrollingFrameRef ~= nil

	return React.createElement("Frame", {
		[React.Tag] = props.layoutTag,
		Size = UDim2.new(1, 0, if hasScrollingFrameRef then 0 else 1, 0),
		AutomaticSize = if hasScrollingFrameRef then Enum.AutomaticSize.Y else nil,
		BorderSizePixel = 0,
		BackgroundTransparency = if props.backgroundStyle then props.backgroundStyle.Transparency else 0,
		BackgroundColor3 =
			if props.backgroundStyle then props.backgroundStyle.Color3 else tokens.Color.Surface.Surface_0.Color3,
		ref = ref,
		ClipsDescendants = props.clipsDescendantsOverride == nil or props.clipsDescendantsOverride,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		PageTopPadding = if props.pageTopPadding and props.pageTopPadding > 0
			then React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, props.pageTopPadding),
			})
			else nil,

		PageHeader = if flag2 then nil
			elseif props.includeNavigationHeaderBar then React.createElement(SduiPageNavigationHeader, {
				title = title,
				contentTag = props.headerContentTag or CompositionTags.ContentRegion.Header,
				layoutOrder = 1,
				renderUtilities = props.renderUtilities,
				navButtonType = props.navButtonType or NavButtonType.back,
				closeCallback = closeCallback,
				scrollAwayHeader = props.scrollAway ~= nil,
			})
			else nil,

		PageBody = if isLoading then (if props.loadingSlot then props.loadingSlot else React.createElement(
				Foundation.View,
				{ Size = UDim2.new(1, 0, 1, 0) },
				React.createElement(Loading, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				})
			))
			elseif isError
			then (if props.errorSlot then props.errorSlot else React.createElement(SduiPageErrorState, {
				refresh = props.refresh,
			}))
			else React.createElement("Frame", {
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, if hasScrollingFrameRef then 0 else 1, 0),
				AutomaticSize = if hasScrollingFrameRef then Enum.AutomaticSize.Y else nil,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				ref = ref2,
			}, {
				UIFlexItem = if hasScrollingFrameRef
					then nil
					else React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
				Content = if flag2 then nil elseif props.resolvedSlot then props.resolvedSlot else element,
			}),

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
					StyleLink = if FFlagSduiPageEntrySnackbarStyleLink
						then React.createElement("StyleLink", { StyleSheet = styleSheet })
						else nil,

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

if FFlagSduiPageEntryUseSharedHooks then
	return React.memo(React.forwardRef(SduiPageEntryPoint))
end
return React.memo(SduiPageEntryPoint)