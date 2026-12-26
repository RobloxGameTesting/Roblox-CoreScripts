local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local InputPlatform = require(Foundation.Enums.InputPlatform)
local InputSize = require(Foundation.Enums.InputSize)
local Placement = require(Foundation.Enums.Placement)
local ShortcutSeparator = require(Foundation.Enums.ShortcutSeparator)
local ShortcutVariant = require(Foundation.Enums.ShortcutVariant)

local useInputPlatform = require(Foundation.Utility.useInputPlatform)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local KeyCap = require(script.Parent.KeyCap)
local Separator = require(script.Parent.Separator)
local keyDisplay = require(script.Parent.keyDisplay)
local useShortcutVariants = require(script.Parent.useShortcutVariants)

local v = {
	size = InputSize.XSmall,
	placement = Placement.Start,
	variant = ShortcutVariant.Standard,
	testId = "--foundation-shortcut",
}

local function Shortcut(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local platform = useInputPlatform()
	local variantProps = useShortcutVariants(tokens, result.size, result.variant)

	local children = {}

	local count, count2 = 0, 0

	for layoutOrder, v2 in result.shortcut do
		if v2.separator ~= nil then
			count2 += 1
			children[`Separator{count2}`] = React.createElement(Separator, {
				separator = v2.separator,
				variantProps = variantProps,
				LayoutOrder = layoutOrder,
				testId = `{result.testId}--separator-{count2}`,
			})
		elseif v2.keyCode ~= nil and not keyDisplay.isNonDisplayable(v2.keyCode) then
			count += 1
			children[`Key{count}`] = React.createElement(KeyCap, {
				keyCode = v2.keyCode,
				platform = platform,
				variantProps = variantProps,
				LayoutOrder = layoutOrder,
				testId = `{result.testId}--key-{count}`,
			})
		end
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = variantProps.container.tag,
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, variantProps.container.gap),
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			ref = ref,
		}),
		{
			Keys = React.createElement(View, {
				tag = variantProps.keys.tag,
				LayoutOrder = if result.placement == Placement.End then 2 else 1,
				testId = `{result.testId}--keys`,
			}, children),
			Keybinding = if result.keybinding ~= nil and result.keybinding ~= ""
				then React.createElement(Text, {
					Text = result.keybinding,
					tag = variantProps.keybinding.tag,
					LayoutOrder = if result.placement == Placement.End then 1 else 2,
					testId = `{result.testId}--keybinding`,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Shortcut))