local AppSplitView = script:FindFirstAncestor("AppSplitView")
local parent = AppSplitView.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local AppComposition = require(parent.AppComposition)
local Signals = require(parent.Signals)
local Display = require(parent.Display)
local FFlagFixSplitPaneGamepadLayoutJitter = require(parent.SharedFlags).FFlagFixSplitPaneGamepadLayoutJitter

local PaneResizer = require(AppSplitView.Components.PaneResizer)
local useSplitViewResize = require(AppSplitView.Hooks.useSplitViewResize)
local Enums = require(AppSplitView.Common.Enums)

local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local CompositionStyleSheet = AppComposition.CompositionStyleSheet
local CompositionTags = AppComposition.CompositionTags
local getRegionOverrides = AppComposition.getRegionOverrides
local RegionName = AppComposition.RegionName

local function getPlatformScale(p) -- 1 equivalent call inferred from this helper
	local displayStore = Display.GetDisplayStore(p)
	return if displayStore.getPlatformScale then displayStore.getPlatformScale(p) else 1
end

local computed = Signals.createComputed(function(p)
	local regionOverrides
	if getRegionOverrides and RegionName then
		regionOverrides = getRegionOverrides(RegionName.NavigationRegion)
	end

	local widthScale = if regionOverrides and regionOverrides.widthScale then regionOverrides.widthScale else 0
	return widthScale * getPlatformScale(p) -- inferred equivalent call
end)

local computed2 = Signals.createComputed(function(p)
	local regionOverrides
	if getRegionOverrides and RegionName then
		regionOverrides = getRegionOverrides(RegionName.SupportRegion)
	end

	local widthScale
	if regionOverrides and regionOverrides.widthScale then
		widthScale = regionOverrides.widthScale
	else
		widthScale = 0
	end

	return Display.GetDisplayStore(p).getViewportSize(p).X * widthScale
end)

local backgroundStyle = { Transparency = 1 }

local function SplitView(props)
	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(computed2)

	local variant = props.variant or Enums.SplitVariant.SplitRight

	local navWidth
	if props.navigationPane then
		navWidth = if props.navigationPane.width ~= nil then props.navigationPane.width else signalState
	else
		navWidth = 0
	end

	local supportWidth
	if props.supportPane then
		supportWidth = if props.supportPane.width ~= nil then props.supportPane.width else signalState2
	else
		supportWidth = 0
	end

	local supportPaneMode = props.supportPaneMode or Enums.SupportPaneMode.Normal
	local isExpanded = supportPaneMode == Enums.SupportPaneMode.Expanded
	local isCollapsed = supportPaneMode == Enums.SupportPaneMode.Collapsed
	local isCollapsing = supportPaneMode == Enums.SupportPaneMode.Collapsing
	local v = isExpanded or supportPaneMode == Enums.SupportPaneMode.Expanding

	local interactable = not isExpanded

	local flag = props.supportPane ~= nil and not v and not isCollapsed and not isCollapsing

	local interactive = flag
		and props.supportPane ~= nil
		and props.supportPane.resizable == Enums.PaneResizable.Horizontal
		and props.onSupportPaneWidthChanged ~= nil

	local v2 = {
		navWidth = navWidth,
		supportWidth = supportWidth,
		variant = variant,
		hasWidthOverride = props.supportPane ~= nil and props.supportPane.width ~= nil,
		onSupportPaneWidthChanged = props.onSupportPaneWidthChanged,
	}

	local splitViewResize = useSplitViewResize(v2)

	local onAbsoluteSizeChanged = React.useCallback(function(p)
		if not v then
			splitViewResize.onSupportAbsoluteSizeChanged(p)
		end
		if props.onSupportRegionRectChanged then
			props.onSupportRegionRectChanged(p)
		end
	end, { v, splitViewResize.onSupportAbsoluteSizeChanged, props.onSupportRegionRectChanged })

	local tag
	if isExpanded then
		tag = CompositionTags.ContentRegion.Root
	elseif isCollapsed then
		tag = CompositionTags.SupportRegion.Collapsed or CompositionTags.SupportRegion.Root
	else
		tag = CompositionTags.SupportRegion.Root
	end

	local position, size

	if isExpanded then
		position = UDim2.fromScale(0, 0)
		size = UDim2.fromScale(1, 1)
	else
		position = splitViewResize.supportPosition
		size = splitViewResize.supportSize
		if
			FFlagFixSplitPaneGamepadLayoutJitter
			and size == nil
			and supportPaneMode == Enums.SupportPaneMode.Normal
			and supportWidth > 0
		then
			size = UDim2.new(0, supportWidth, 1, 0)
		end
	end

	local supportResizerAbovePane = props.supportResizerAbovePane == true
	local zIndex
	if isExpanded then
		zIndex = 4
	elseif flag and not interactive and not supportResizerAbovePane then
		zIndex = 3
	else
		zIndex = 1
	end

	local contentPosition = splitViewResize.contentPosition
	local contentSize = splitViewResize.contentSize

	return React.createElement(React.Fragment, nil, {
		CompositionStyleSheet = React.createElement(CompositionStyleSheet),

		NavigationPane = if props.navigationPane
			then React.createElement(View, {
				tag = CompositionTags.NavigationRegion.Root,
				Size = UDim2.new(0, navWidth, 1, 0),
				ZIndex = 1,
				Interactable = interactable,
				backgroundStyle = backgroundStyle,
			}, { Slot = props.navigationPane.element })
			else nil,

		ContentPane = React.createElement(View, {
			tag = CompositionTags.ContentRegion.Root,
			Position = contentPosition,
			Size = contentSize,
			ZIndex = 1,
			Interactable = interactable,
			backgroundStyle = backgroundStyle,
			onAbsoluteSizeChanged = props.onContentRegionRectChanged,
			onAbsolutePositionChanged = props.onContentRegionRectChanged,
		}, props.children),

		SupportPane = if props.supportPane
			then React.createElement(View, {
				tag = tag,
				Position = position,
				Size = size,
				ZIndex = zIndex,
				backgroundStyle = backgroundStyle,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				onAbsolutePositionChanged = props.onSupportRegionRectChanged,
			}, { Slot = props.supportPane.element })
			else nil,

		SupportResizer = if flag
			then React.createElement(PaneResizer, {
				Name = "SupportResizer",
				interactive = interactive,
				position = splitViewResize.resizerPosition,
				hitWidth = splitViewResize.resizerHitWidth,
				ZIndex = if interactive or supportResizerAbovePane then 3 else 2,
				onDrag = if interactive then splitViewResize.onResizerDrag else nil,
				onDragEnd = if interactive then splitViewResize.onResizerDragEnd else nil,
			})
			else nil,
	})
end

return React.memo(SplitView)