local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local AppPageShell = require(parent.AppPageShell)
local AppCommonLib = require(parent.AppCommonLib)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local Constants = require(parent.DiscoveryTypes).Constants

local PageContext = AppPageShell.PageContext
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local SharedFlags = require(parent.SharedFlags)
local FFlagSduiCollectionGridRevealRows = SharedFlags.FFlagSduiCollectionGridRevealRows
local FFlagAppPageShellScrollToTopFocus = SharedFlags.FFlagAppPageShellScrollToTopFocus
local FFlagLuaAppSduiHomeFriendCarousel = SharedFlags.FFlagLuaAppSduiHomeFriendCarousel

local SduiFeedItem = require(SduiSharedUtilities.SduiFeedItem)
local SduiVerticalFeedRules = require(SduiSharedUtilities.SduiVerticalFeedRules)

local function SduiListRow(props)
	local page = React.useContext(PageContext)
	local config = props.config
	local layoutOrder = props.index
	local refreshSignal = props.refreshSignal

	local componentType = props.componentType
	local childLocalAnalyticsData = React.useMemo(function()
		return SduiVerticalFeedRules.getChildLocalAnalyticsData(layoutOrder, componentType)
	end, { layoutOrder, componentType })

	local startRowGetter = config.startRowGetter
	local extraLocalPropSignals = React.useMemo(function()
		return if startRowGetter ~= nil then { startRow = startRowGetter } else nil
	end, { startRowGetter })

	local extraLocalProps = React.useMemo(function()
		return {
			startRow = if startRowGetter == nil then layoutOrder else nil,
			setDisplayedRowCount = if FFlagSduiCollectionGridRevealRows then config.setDisplayedRowCount else nil,

			index = layoutOrder,
			selectionOrderBase = if FFlagAppPageShellScrollToTopFocus
				then Constants.SORT_SELECTION_ORDER_BASE + layoutOrder * Constants.SORT_INDEX_SELECTION_ORDER_MULTIPLIER
				else nil,

			verticalScrollingFrameRef = page.verticalScrollingFrameRef,
			scrollViewPositionChangedSignal = page.scrollViewPositionChangedSignal,
			refreshSignal = if FFlagLuaAppSduiHomeFriendCarousel then refreshSignal else nil,
		}
	end, { config, layoutOrder, startRowGetter, page, refreshSignal })

	return React.createElement(SduiFeedItem, {
		layoutOrder = layoutOrder,
		zIndex = SduiVerticalFeedRules.getChildZIndex(config, layoutOrder),
		index = layoutOrder,
		impressionsTag = props.impressionsTag,
		selectionBehaviorLeft = props.selectionBehaviorLeft,
		selectionBehaviorRight = props.selectionBehaviorRight,
		defaultFocusRef = if FFlagAppPageShellScrollToTopFocus and layoutOrder == 1 then props.defaultFocusRef else nil,
	}, {
		Wrapper = React.createElement(getSduiComponentWrapper(config), {
			debugName = props.debugName,
			componentConfig = config,
			sduiContext = props.sduiContext,
			localAnalyticsData = childLocalAnalyticsData,
			extraLocalProps = extraLocalProps,
			extraLocalPropSignals = extraLocalPropSignals,
		}),
	})
end

return React.memo(SduiListRow)