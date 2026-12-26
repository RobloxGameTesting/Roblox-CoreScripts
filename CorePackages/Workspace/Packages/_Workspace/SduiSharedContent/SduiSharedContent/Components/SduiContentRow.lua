local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local SduiCompat = require(parent.SduiCompat)
local FFlagSDUIContentRowSelectable = require(SduiSharedContent.Flags.FFlagSDUIContentRowSelectable)
local FFlagSduiContentRowTrailingHover = require(parent.SharedFlags).FFlagSduiContentRowTrailingHover

local FFlagSduiContentRowTrailingHoverPointerOnly = require(SduiSharedContent.Flags.FFlagSduiContentRowTrailingHoverPointerOnly)

local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local CursorType = Foundation.Enums.CursorType
local useCursor = Foundation.Hooks.useCursor

local function SduiContentRow(props)
	local callback
	local v

	if FFlagSduiContentRowTrailingHover then
		local isPointer
		if FFlagSduiContentRowTrailingHoverPointerOnly then
			isPointer = Responsive.useLastInput() == Responsive.Input.Pointer
		end

		local state, setState = React.useState(false)
		callback = React.useCallback(
			function(p)
				setState(p == ControlState.Hover or p == ControlState.Pressed)
			end,
			{}
		)

		if props.trailingHover ~= nil and state and (not FFlagSduiContentRowTrailingHoverPointerOnly or isPointer) then
			v = props.trailingHover
		else
			v = props.trailing
		end
	end
	local selectable = FFlagSDUIContentRowSelectable and props.selectable == true
	local cursor = if FFlagSDUIContentRowSelectable then useCursor(CursorType.RoundedRect) else nil

	return React.createElement(View, {
		tag = if props.tag then props.tag else "row auto-y gap-large",
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		ZIndex = props.zIndex,
		Active = props.onActivated ~= nil,
		onActivated = props.onActivated,
		onStateChanged = if FFlagSduiContentRowTrailingHover and props.trailingHover ~= nil then callback else nil,

		selection = {
			Selectable = selectable,
			SelectionImageObject = if selectable then cursor else nil,
		},
		stateLayer = {
			affordance = props.stateLayerAffordance or Foundation.Enums.StateLayerAffordance.None,
		},
		testId = props.testId,
	}, {
		LeadingColumn = if props.leading
			then React.createElement(View, {
				LayoutOrder = 1,
				tag = props.leadingTag or "col auto-xy",
			}, props.leading)
			else nil,

		ContentColumn = if props.content
			then React.createElement(View, {
				LayoutOrder = 2,
				tag = props.contentTag or "col fill gap-small auto-xy",
			}, props.content)
			else nil,

		TrailingColumn = if (if FFlagSduiContentRowTrailingHover then v else props.trailing)
			then React.createElement(View, {
				LayoutOrder = 3,
				tag = props.trailingTag or "col auto-xy",
			}, if FFlagSduiContentRowTrailingHover then v else props.trailing)
			else nil,
	})
end

return React.memo(SduiContentRow)