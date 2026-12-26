local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Constants = require(Foundation.Constants)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local Sheet = script:FindFirstAncestor("Sheet")
local SheetContext = require(Sheet.SheetContext)
local SheetType = require(Sheet.SheetType)

local Flags = require(Foundation.Utility.Flags)
local ScrollView = require(Foundation.Components.ScrollView)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local devAssert = require(Foundation.Utility.devAssert)
local isScrollingFrameOverflowingY = require(Foundation.Utility.isScrollingFrameOverflowingY)

local useComposedRef = ReactUtils.useComposedRef

local function getMaxCanvasPositionY(scrollingFrame): number -- 3 equivalent calls inferred from this helper
	return math.max(0, scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y)
end

local function SheetContent(props, ref)
	local tokens = useTokens()
	local sheet = React.useContext(SheetContext)

	local innerScrollingEnabled = sheet.innerScrollingEnabled
	local setInnerScrollY = sheet.setInnerScrollY
	local innerScrollingRef = sheet.innerScrollingRef
	local actionsHeight = sheet.actionsHeight
	local sheetContentHeight = sheet.sheetContentHeight
	local setHasActionsDivider = sheet.setHasActionsDivider
	local bottomPadding = sheet.bottomPadding
	local hasHeader = sheet.hasHeader
	local hasFullBleed = sheet.hasFullBleed
	local fullBleedHeight = sheet.fullBleedHeight
	local sheetType = sheet.sheetType
	local testId = sheet.testId
	assert(
		innerScrollingEnabled
			and setInnerScrollY
			and actionsHeight
			and setHasActionsDivider
			and bottomPadding
			and hasHeader
			and testId,
		"SheetContent must be used within a Sheet"
	)

	local isReversed = props.isReversed == true
	local contentRevealOffset = if isReversed then sheet.contentRevealOffset else nil
	devAssert(
		not (isReversed and hasFullBleed),
		"Sheet.Content with isReversed=true is unsupported when used with Sheet.FullBleed"
	)
	local setIsContentReversed = sheet.setIsContentReversed
	React.useLayoutEffect(function()
		if not isReversed or not setIsContentReversed then
			return nil
		end
		setIsContentReversed(true)
		return function()
			setIsContentReversed(false)
		end
	end, { isReversed, setIsContentReversed })

	local state, setState = React.useBinding(false)
	local ref2 = React.useRef(true)
	local windowSizeY, setWindowSizeY = React.useBinding(0)

	local callback = React.useCallback(function(scrollingFrame)
		if isReversed and ref2.current then
			scrollingFrame.CanvasPosition = Vector2.new(0, getMaxCanvasPositionY(scrollingFrame)) -- inferred equivalent call
		end
		setInnerScrollY(scrollingFrame.CanvasPosition.Y)

		local scrollingFrameOverflowingY = isScrollingFrameOverflowingY(scrollingFrame, 1)

		if isReversed then
			setWindowSizeY(scrollingFrame.AbsoluteWindowSize.Y)
			setHasActionsDivider(getMaxCanvasPositionY(scrollingFrame) - scrollingFrame.CanvasPosition.Y > 1) -- inferred equivalent call
		else
			setHasActionsDivider(scrollingFrameOverflowingY)
		end
		setState(scrollingFrameOverflowingY)
	end, { isReversed, setHasActionsDivider, setInnerScrollY })

	local state2, setState2 = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, {})

	local position = if contentRevealOffset
		then contentRevealOffset:map(function(yOffset: number)
			return UDim2.fromOffset(0, yOffset)
		end)
		else nil

	local size = if contentRevealOffset
		then React.joinBindings({ windowSizeY = windowSizeY, revealOffset = contentRevealOffset }):map(function(value)
			return UDim2.new(1, 0, 0, math.max(0, value.windowSizeY - value.revealOffset))
		end)
		elseif isReversed then windowSizeY:map(function(yOffset: number)
			return UDim2.new(1, 0, 0, yOffset)
		end)
		else nil

	local isBottom = sheetType == SheetType.Bottom

	local udim = if props.isContentFullBleed then nil else UDim.new(0, tokens.Padding.Small)
	local flag = sheetType == SheetType.Side and not props.isContentFullBleed

	local v = props.Selectable == nil or props.Selectable

	local selectable = if state
		then state:map(function(flag: boolean)
			return v and flag
		end)
		else nil

	local isVerticalSheetGesture = sheet.isVerticalSheetGesture

	local contentInteractionSinkContainer = React.createElement("Folder", nil, {
		ContentInteractionSink = if isVerticalSheetGesture
			then React.createElement(View, {
				Size = UDim2.fromScale(1, 1),
				Selectable = false,
				ZIndex = 2,
				testId = `{testId}--content--interaction-sink`,
				stateLayer = { affordance = StateLayerAffordance.None },
				onActivated = Dash.noop,
			})
			else nil,
	})

	local scrollingFrameRef = useComposedRef(
		innerScrollingRef,
		props.scrollingFrameRef
	)

	local children = React.createElement(View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		Position = position,
		Size = size,
		padding = if Flags.FoundationSideSheetInternalDrawer and flag
			then {
				left = UDim.new(0, tokens.Padding.Medium),
				right = UDim.new(0, tokens.Padding.Medium + tokens.Padding.Small),
			}
			else nil,

		tag = {
			["col align-x-center gap-medium size-full-0 auto-y"] = true,
			["padding-x-medium"] = if Flags.FoundationSideSheetInternalDrawer
				then not props.isContentFullBleed and not flag
				else not props.isContentFullBleed,
			["align-y-bottom"] = isReversed,
		},
	}, {
		FullBleedSpacer = if hasFullBleed and fullBleedHeight
			then React.createElement(View, {
				Size = fullBleedHeight:map(function(value: number)
					return UDim2.new(1, 0, 0, math.max(0, value))
				end),
				LayoutOrder = Constants.MIN_LAYOUT_ORDER,
				testId = `{testId}--content--full-bleed-spacer`,
			})
			else nil,

		Children = React.createElement(React.Fragment, nil, props.children),
		ContentInteractionSinkContainer = contentInteractionSinkContainer,
	})

	local scrollView = React.createElement(ScrollView, {
		scrollingFrameRef = scrollingFrameRef,
		ZIndex = 1,
		selection = {
			Selectable = selectable,
			NextSelectionUp = props.NextSelectionUp,
			NextSelectionDown = props.NextSelectionDown,
			NextSelectionLeft = props.NextSelectionLeft,
			NextSelectionRight = props.NextSelectionRight,
		},
		scroll = {
			ScrollingEnabled = innerScrollingEnabled,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = if sheetContentHeight
				then state2:map(function(yOffset: number)
					return UDim2.new(1, 0, 0, yOffset)
				end)
				else UDim2.fromScale(1, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		},
		Size = if sheetContentHeight then UDim2.fromScale(1, 1) else nil,
		Position = if contentRevealOffset
			then contentRevealOffset:map(function(value: number)
				return UDim2.fromOffset(0, -value)
			end)
			else nil,

		padding = {
			top = hasHeader:map(function(flag: boolean): UDim
				if flag or hasFullBleed then
					return UDim.new(0, 0)
				end
				return UDim.new(0, if isBottom then tokens.Padding.Small else tokens.Margin.Small)
			end),
			bottom = if isBottom
				then actionsHeight:map(function(value: number)
					return UDim.new(0, value + bottomPadding + tokens.Margin.Small)
				end)
				else UDim.new(0, tokens.Padding.Small),
			left = udim,
			right = if Flags.FoundationSideSheetInternalDrawer and flag then nil else udim,
		},
		ClipsDescendants = not isBottom or hasHeader,
		onCanvasPositionChanged = function(scrollingFrame)
			if isReversed then
				ref2.current = getMaxCanvasPositionY(scrollingFrame) - scrollingFrame.CanvasPosition.Y <= 1 -- inferred equivalent call
				setHasActionsDivider(not ref2.current)
			end
			setInnerScrollY(scrollingFrame.CanvasPosition.Y)
		end,
		onAbsoluteCanvasSizeChanged = callback,
		onAbsoluteWindowSizeChanged = callback,
		testId = `{testId}--content`,
		tag = contentRevealOffset and "size-full" or "fill size-full-0 auto-y",
		ref = ref,
	}, children)

	if contentRevealOffset then
		return React.createElement(View, {
			ClipsDescendants = true,
			ZIndex = 1,
			tag = "fill size-full-0",
			testId = `{testId}--content--viewport`,
		}, { ScrollView = scrollView })
	end

	return scrollView
end

return React.memo(React.forwardRef(SheetContent))