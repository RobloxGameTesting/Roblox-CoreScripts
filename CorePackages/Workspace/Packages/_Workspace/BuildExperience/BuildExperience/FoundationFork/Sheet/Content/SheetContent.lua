local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local React = require(parent.React)
local useTokens = require(foundation.Providers.Style.useTokens)

local Constants = require(foundation.Constants)

local Sheet = script:FindFirstAncestor("Sheet")
local SheetContext = require(Sheet.SheetContext)
local SheetType = require(Sheet.SheetType)

local ScrollView = require(foundation.Components.ScrollView)
local Types = require(foundation.Components.Types)
local View = require(foundation.Components.View)
local isScrollingFrameOverflowingY = require(foundation.Utility.isScrollingFrameOverflowingY)

local function SheetContent(props, ref)
	local tokens = useTokens()
	local sheet = React.useContext(SheetContext)

	local innerScrollingEnabled = sheet.innerScrollingEnabled
	local setInnerScrollY = sheet.setInnerScrollY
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

	local state, setState = React.useBinding(false)

	local callback = React.useCallback(function(scrollingFrame)
		setInnerScrollY(scrollingFrame.CanvasPosition.Y)

		local scrollingFrameOverflowingY = isScrollingFrameOverflowingY(scrollingFrame, 1)

		setHasActionsDivider(scrollingFrameOverflowingY)
		setState(scrollingFrameOverflowingY)
	end, { setHasActionsDivider, setInnerScrollY })

	local state2, setState2 = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, {})

	local isBottom = sheetType == SheetType.Bottom

	local v = props.Selectable == nil or props.Selectable

	local selectable = if state
		then state:map(function(flag: boolean)
			return v and flag
		end)
		else nil

	return React.createElement(
		ScrollView,
		{
			scrollingFrameRef = props.scrollingFrameRef,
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
				left = UDim.new(0, tokens.Padding.Small),
				right = UDim.new(0, tokens.Padding.Small),
			},
			ClipsDescendants = not isBottom or hasHeader,
			onCanvasPositionChanged = function(scrollingFrame)
				setInnerScrollY(scrollingFrame.CanvasPosition.Y)
			end,
			onAbsoluteCanvasSizeChanged = callback,
			onAbsoluteWindowSizeChanged = callback,
			testId = `{testId}--content`,
			tag = "fill size-full-0 auto-y",
			ref = ref,
		},
		React.createElement(View, {
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			tag = "col align-x-center gap-medium size-full-0 auto-y padding-x-medium",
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
		})
	)
end

return React.memo(React.forwardRef(SheetContent))