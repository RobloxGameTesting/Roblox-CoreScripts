local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local FFlagShareSheetDesktopReadiness = require(ShareSheet.Flags.FFlagShareSheetDesktopReadiness)
local FFlagShareSheetScrollArrows = require(ShareSheet.Flags.FFlagShareSheetScrollArrows)
local ShareSheetRowWithScrollArrows = require(script.Parent.ShareSheetRowWithScrollArrows)

local ScrollView = Foundation.ScrollView
local Visibility = Foundation.Enums.Visibility
local useTokens = Foundation.Hooks.useTokens

local function ShareSheetRow(props)
	if FFlagShareSheetScrollArrows and not FFlagShareSheetDesktopReadiness then
		return React.createElement(ShareSheetRowWithScrollArrows, props)
	end

	local tokens = useTokens()
	local offset = if FFlagShareSheetDesktopReadiness then props.margin else tokens.Padding.XLarge

	return React.createElement(ScrollView, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		padding = {
			left = UDim.new(0, offset),
			right = UDim.new(0, offset),
		},
		scroll = {
			AutomaticSize = Enum.AutomaticSize.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollingEnabled = if FFlagShareSheetDesktopReadiness then props.isScrollingEnabled else nil,
			scrollBarVisibility = Visibility.None,
		},
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, if FFlagShareSheetDesktopReadiness then props.gap else tokens.Padding.Medium),
		},
	}, props.children)
end

return ShareSheetRow