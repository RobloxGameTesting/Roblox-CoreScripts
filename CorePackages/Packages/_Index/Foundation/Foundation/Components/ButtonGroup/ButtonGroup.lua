local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Button = require(Foundation.Components.Button)
local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local FillBehavior = require(Foundation.Enums.FillBehavior)
local IconButton = require(Foundation.Components.IconButton)
local InputSize = require(Foundation.Enums.InputSize)
local Orientation = require(Foundation.Enums.Orientation)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local devAssert = require(Foundation.Utility.devAssert)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	maxButtonCount = 3,
	orientation = Orientation.Horizontal,
	size = InputSize.Medium,
	testId = "--foundation-button-group",
}

local byVariant = {
	[ButtonVariant.Standard] = ButtonVariant.Standard,
	[ButtonVariant.Emphasis] = ButtonVariant.Emphasis,
	[ButtonVariant.SoftEmphasis] = ButtonVariant.SoftEmphasis,
	[ButtonVariant.Utility] = ButtonVariant.Utility,
	[ButtonVariant.Alert] = ButtonVariant.Alert,
}

local function ButtonGroup(p, ref)
	local result = withDefaults(p, v)

	devAssert(
		#result.buttons <= result.maxButtonCount,
		`ButtonGroup: a maximum of {result.maxButtonCount} buttons is supported, got {#result.buttons}.`
	)

	local isVertical = result.orientation == Orientation.Vertical
	local sizefull0autoy = isVertical or result.fillBehavior == FillBehavior.Fill

	local fill = if not isVertical and sizefull0autoy then FillBehavior.Fill else nil
	local children = {}

	for layoutOrder, button in result.buttons do
		local kind = button.kind or "Button"
		local text = `{layoutOrder}-{button.text}`

		if kind == "IconButton" then
			devAssert(button.icon ~= nil, `ButtonGroup: icon is required for IconButton items (index {layoutOrder}).`)
			children[text] = React.createElement(IconButton, {
				icon = button.icon,
				onActivated = button.onActivated,
				variant = if button.variant then byVariant[button.variant] else nil,
				isDisabled = button.isDisabled,
				isCircular = button.isCircular,
				inputDelay = button.inputDelay,
				ref = button.ref,

				size = result.size,
				LayoutOrder = layoutOrder,
				testId = button.testId or `{result.testId}--button-{layoutOrder}`,
			})
		else
			children[text] = React.createElement(Button, {
				text = button.text,
				onActivated = button.onActivated,
				variant = button.variant,
				isDisabled = button.isDisabled,
				isLoading = button.isLoading,
				icon = if typeof(button.icon) == "string" then button.icon else nil,
				inputDelay = button.inputDelay,
				ref = button.ref,

				size = result.size,
				fillBehavior = fill,
				LayoutOrder = layoutOrder,
				testId = button.testId or `{result.testId}--button-{layoutOrder}`,
			})
		end
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = {
				["gap-small"] = true,
				["col flex-x-fill"] = isVertical,
				row = not isVertical and sizefull0autoy,
				["row wrap"] = not isVertical and not sizefull0autoy,
				["size-full-0 auto-y"] = sizefull0autoy,
				["auto-xy"] = not sizefull0autoy,
			},
			ref = ref,
		}),
		children
	)
end

return React.memo(React.forwardRef(ButtonGroup))