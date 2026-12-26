local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BaseMenu = require(Foundation.Components.BaseMenu)
local Popover = require(Foundation.Components.Popover)
local Types = require(Foundation.Components.Types)

local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputSize = require(Foundation.Enums.InputSize)
local InputVariant = require(Foundation.Enums.InputVariant)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local Radius = require(Foundation.Enums.Radius)

local DropdownControl = require(script.Parent.DropdownControl)
local markSelectedItem = require(script.Parent.markSelectedItem)

local v = {
	variant = InputVariant.Standard,
	width = UDim.new(0, 400),
	size = InputSize.Medium,
	testId = "--foundation-dropdown",
}

local side = { position = PopoverSide.Bottom, offset = 5 }

local function Dropdown(props, p)
	local result = withDefaults(props, v)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)
	local state2, setState2 = React.useState(nil)
	local inputRef = React.useCallback(function(current)
		ref.current = current
		setState2(current)
	end, {})
	React.useImperativeHandle(p, function()
		return state2
	end, { state2 })

	local width, setWidth = React.useBinding(result.width)

	local items, item = markSelectedItem(result.items, result.value)

	local onActivated = React.useCallback(function()
		setState(function(flag)
			return not flag
		end)
	end, {})

	local onPressedOutside = React.useCallback(function()
		setState(false)
	end, {})

	local onActivated2 = React.useCallback(function(p)
		setState(false)
		result.onItemChanged(p)
	end, { result.onItemChanged })

	result.onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if props.onAbsoluteSizeChanged then
			props.onAbsoluteSizeChanged(guiObject)
		end
		setWidth(UDim.new(0, guiObject.AbsoluteSize.X))
	end, { setWidth, props.onAbsoluteSizeChanged })

	return React.createElement(Popover.Root, { isOpen = state }, {
		DropdownControl = React.createElement(
			DropdownControl,
			withCommonProps(result, {
				variant = result.variant,
				onActivated = onActivated,
				hasError = result.hasError,
				isDisabled = result.isDisabled,
				item = item,
				placeholder = result.placeholder,
				isMenuOpen = state,
				width = result.width,
				size = result.size,
				label = result.label,
				hint = result.hint,
				inputRef = inputRef,
				Selectable = result.Selectable,
				NextSelectionUp = result.NextSelectionUp,
				NextSelectionDown = result.NextSelectionDown,
				NextSelectionLeft = result.NextSelectionLeft,
				NextSelectionRight = result.NextSelectionRight,
			})
		),

		Anchor = React.createElement(Popover.Anchor, { anchorRef = ref }),
		Menu = React.createElement(
			Popover.Content,
			{
				hasArrow = false,
				align = PopoverAlign.End,
				side = side,
				onPressedOutside = onPressedOutside,
				radius = Radius.Medium,
				selection = result.selection,
				selectionGroup = result.selectionGroup,
			},
			React.createElement(BaseMenu.Root, {
				size = result.size,
				couldGrow = true,
				width = width,
				items = items,
				maxHeight = result.maxHeight,
				onActivated = onActivated2,
				radius = Radius.Medium,
				scrollingFrameRef = result.scrollingFrameRef,
				testId = `{result.testId}--menu`,
			})
		),
	})
end

return React.memo(React.forwardRef(Dropdown))