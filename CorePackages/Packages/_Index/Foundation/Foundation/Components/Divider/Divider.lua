local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local DividerVariant = require(Foundation.Enums.DividerVariant)
local Orientation = require(Foundation.Enums.Orientation)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useDividerVariants = require(script.Parent.useDividerVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	variant = DividerVariant.Default,
	orientation = Orientation.Horizontal,
	testId = "--foundation-divider",
}

local function Divider(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local dividerVariants = useDividerVariants(tokens, result.variant, result.orientation)
	local flag = result.variant == DividerVariant.Heavy and result.orientation ~= Orientation.Vertical

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = dividerVariants.container.tag,
			ref = ref,
		}),
		{
			DividerStroke = React.createElement(View, {
				Size = dividerVariants.stroke.Size,
				backgroundStyle = dividerVariants.stroke.backgroundStyle,
			}),
			DividerLine = if flag
				then React.createElement(View, {
					tag = dividerVariants.line.tag,
					Position = dividerVariants.line.position,
					backgroundStyle = dividerVariants.line.backgroundStyle,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Divider))