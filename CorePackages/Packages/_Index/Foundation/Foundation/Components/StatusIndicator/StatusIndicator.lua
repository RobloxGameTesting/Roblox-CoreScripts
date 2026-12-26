local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local devAssert = require(Foundation.Utility.devAssert)
local useStatusIndicatorVariants = require(script.Parent.useStatusIndicatorVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)

local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)

local StatusIndicatorShape = require(Foundation.Enums.StatusIndicatorShape)

local ValidNumericVariants = require(script.Parent.ValidNumericVariants)

local v = {
	variant = StatusIndicatorVariant.Standard,
	shape = StatusIndicatorShape.Circle,
	size = StatusIndicatorSize.Small,
	max = math.huge,
	testId = "--foundation-status-indicator",
}

local function StatusIndicator(p, ref)
	local result = withDefaults(p, v)
	local v2 = if result.value then StatusIndicatorShape.Circle else result.shape

	if result.value ~= nil then
		devAssert(
			ValidNumericVariants[result.variant],
			`{result.variant} is not a supported numeric variant. The following are valid numeric variants: {table.concat(
				Dash.filter(Dash.keys(ValidNumericVariants), function(key, _)
					return ValidNumericVariants[key] == true
				end),
				","
			)}`
		)
	end

	local tokens = useTokens()
	local hasValue = result.value ~= nil

	local statusIndicatorVariants = useStatusIndicatorVariants(
		tokens, result.variant, hasValue, v2, result.size, result.mask
	)

	local callback = React.useCallback(function(p: number): string
		if result.max and p > result.max then
			return `{result.max}+`
		end
		return tostring(p)
	end, { result.max })

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = statusIndicatorVariants.container.tag,
			backgroundStyle = if statusIndicatorVariants.container.backgroundStyle
				then statusIndicatorVariants.container.backgroundStyle
				else nil,

			stroke = if result.mask then statusIndicatorVariants.stroke else nil,
			ref = ref,
			Size = statusIndicatorVariants.container.size,
		}),
		{
			Text = if hasValue and statusIndicatorVariants.content.style
				then React.createElement(Text, {
					Text =
						if ReactIs.isBinding(result.value) then result.value:map(callback) else callback(result.value),
					textStyle = statusIndicatorVariants.content.style,
					fontStyle = {
						Font = statusIndicatorVariants.content.font,
						FontSize = statusIndicatorVariants.content.typography.FontSize,
						LineHeight = statusIndicatorVariants.content.typography.LineHeight,
					},
					tag = statusIndicatorVariants.content.tag,
					testId = `{result.testId}--text`,
				})
				else nil,

			InnerRing = if v2 == StatusIndicatorShape.Ring and statusIndicatorVariants.ring
				then React.createElement(View, {
					tag = statusIndicatorVariants.ring.tag,
					Size = statusIndicatorVariants.ring.size,
					testId = `{result.testId}--ring`,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(StatusIndicator))