local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BaseMenu = require(Foundation.Components.BaseMenu)
local Popover = require(Foundation.Components.Popover)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputSize = require(Foundation.Enums.InputSize)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local Radius = require(Foundation.Enums.Radius)

local v = {
	size = InputSize.Medium,
	side = PopoverSide.Bottom,
	align = PopoverAlign.Start,
	testId = "--foundation-menu",
}

local function Menu(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local standard = tokens.Stroke.Standard

	return React.createElement(Popover.Root, {
		isOpen = result.isOpen,
		testId = result.testId,
	}, {
		Anchor = React.createElement(
			Popover.Anchor,
			withCommonProps(result, { anchorRef = result.anchorRef }),
			if result.anchorRef then nil else result.children
		),
		Content = React.createElement(
			Popover.Content,
			{
				side = {
					position = result.side,
					offset = standard + tokens.Padding.Small,
				},
				align = result.align,
				hasArrow = false,
				onPressedOutside = result.onPressedOutside,
				backgroundStyle = tokens.Color.Surface.Surface_200,
				radius = Radius.Medium,
				ref = ref,
				selection = result.selection,
				selectionGroup = result.selectionGroup,
				keepMounted = result.keepMounted,
				isFocusable = result.isFocusable,
			},
			React.createElement(React.Fragment, nil, {
				Menu = React.createElement(BaseMenu.Root, {
					items = result.items,
					size = result.size,
					width = result.width,
					maxHeight = result.maxHeight,
					onActivated = result.onActivated,
					onNestedLeafActivated = result.onPressedOutside,
					radius = Radius.Medium,
					isOpen = if result.keepMounted then result.isOpen else nil,
				}),
			})
		),
	})
end

return React.memo(React.forwardRef(Menu))