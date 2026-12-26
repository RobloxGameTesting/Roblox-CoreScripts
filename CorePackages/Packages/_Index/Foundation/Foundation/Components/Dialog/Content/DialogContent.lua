local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ScrollView = require(Foundation.Components.ScrollView)
local Types = require(Foundation.Components.Types)
local Visibility = require(Foundation.Enums.Visibility)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local useScrollBarPadding = require(script.Parent.useScrollBarPadding)
local useDialogVariants = require(script.Parent.Parent.useDialogVariants).useDialogVariants
local useDialog = require(script.Parent.Parent.useDialog)

local function DialogContent(state)
	local scrollBarPadding, v, v2 = useScrollBarPadding()
	local dialogVariants = useDialogVariants()
	local dialog = useDialog()

	state.testId = `{dialog.testId}--content`

	local v3 = state.Selectable == nil or state.Selectable
	return React.createElement(
		ScrollView,
		withCommonProps(state, {
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				scrollBarVisibility = if scrollBarPadding then Visibility.Auto else Visibility.None,
			},
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			selection = {
				Selectable = v3 and scrollBarPadding,

				NextSelectionUp = state.NextSelectionUp,
				NextSelectionDown = state.NextSelectionDown,
				NextSelectionLeft = state.NextSelectionLeft,
				NextSelectionRight = state.NextSelectionRight,
			},
			onAbsoluteCanvasSizeChanged = v2,
			onAbsoluteWindowSizeChanged = v2,
			tag = dialogVariants.content.tag,
		}),
		{
			ScrollPadding = React.createElement("UIPadding", {
				PaddingRight = v:map(function(offset: number)
					return UDim.new(0, offset)
				end),
			}),
			ScrollContent = React.createElement(React.Fragment, nil, state.children),
		}
	)
end

return DialogContent