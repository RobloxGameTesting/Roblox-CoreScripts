local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local AppPageShell = require(parent.AppPageShell)
local AppCommonLib = require(parent.AppCommonLib)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local PageContentMode = AppPageShell.PageContentMode
local PageContext = AppPageShell.PageContext
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local FFlagAppPageShellScrollToTopFocus = require(parent.SharedFlags).FFlagAppPageShellScrollToTopFocus
local FFlagSduiPageCanvasCollectionLayout = require(parent.SharedFlags).FFlagSduiPageCanvasCollectionLayout

local useComponentConfig = require(SduiSharedUtilities.hooks.useComponentConfig)
local useComponentLifecycleTiming = require(SduiSharedUtilities.hooks.useComponentLifecycleTiming)
local useMissingRootWarning = require(SduiSharedUtilities.hooks.useMissingRootWarning)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local FFlagSduiPageListContent = require(parent.SharedFlags).FFlagSduiPageListContent
local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)

local function SduiPageWholeContent(props)
	local page = React.useContext(PageContext)

	local verticalScrollingFrameRef = page.verticalScrollingFrameRef
	local extraLocalProps = React.useMemo(
		function()
			return {
				scrollingFrameRef = verticalScrollingFrameRef,
				verticalScrollingFrameRef = verticalScrollingFrameRef,
				scrollViewPositionChangedSignal = page.scrollViewPositionChangedSignal,
				refreshSignal = props.refreshSignal,
				scrollToSelectionAnimationManagedByParent = true,
				defaultFocusRef = if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
				disableCollectionLayoutStoreProvider = if FFlagSduiPageCanvasCollectionLayout then true else nil,
			}
		end,
		{
			page,
			props.refreshSignal,
			if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
			verticalScrollingFrameRef,
		}
	)

	local sduiComponentWrapper = getSduiComponentWrapper(props.config)
	return React.createElement(sduiComponentWrapper, {
		debugName = `{props.debugName}-content`,
		componentConfig = props.config,
		sduiContext = props.sduiContext,
		localAnalyticsData = props.localAnalyticsData,
		extraLocalProps = extraLocalProps,
	})
end

local function buildWholePageContent(config, data)
	return {
		React.createElement(SduiPageWholeContent, {
			config = config,
			sduiContext = data.sduiContext,
			localAnalyticsData = data.localAnalyticsData,
			debugName = data.debugName,
			refreshSignal = data.refreshSignal,
			defaultFocusRef = if FFlagAppPageShellScrollToTopFocus then data.defaultFocusRef else nil,
		}),
	}
end

local function useSduiPageContent(data)
	local componentConfig = useComponentConfig(data.configKey, data.contentIdentifier)
	if FFlagDataHydrationAccountReset then
		useMissingRootWarning(data.configKey, componentConfig)
	end
	useComponentLifecycleTiming(data.pageTimer, componentConfig ~= nil)

	local contentMode = data.contentMode or PageContentMode.Scroll
	local wholePageContent = React.useMemo(
		function()
			if componentConfig == nil then
				return nil
			end
			if contentMode == PageContentMode.Scroll then
				return buildWholePageContent(componentConfig, data)
			end

			return buildWholePageContent(componentConfig, data)
		end,
		{
			componentConfig,
			data,
			contentMode,
		}
	)

	return {
		contentMode = if FFlagSduiPageListContent then PageContentMode.Scroll else contentMode,
		content = { contentSlot = wholePageContent },
	}
end

return useSduiPageContent