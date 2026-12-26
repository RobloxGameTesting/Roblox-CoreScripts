local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local StatusBadgeShape = require(Foundation.Enums.StatusBadgeShape)

local StatusBadgeSize = require(Foundation.Enums.StatusBadgeSize)

local StatusBadgeVariant = require(Foundation.Enums.StatusBadgeVariant)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useStatusBadgeVariants = require(script.Parent.useStatusBadgeVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	variant = StatusBadgeVariant.Standard,
	shape = StatusBadgeShape.Utility,
	size = StatusBadgeSize.Small,
	testId = "--foundation-status-badge",
}

local function StatusBadge(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local statusBadgeVariants = useStatusBadgeVariants(tokens, result.variant, result.shape, result.size)
	local scaledValue = useScaledValue(200)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = statusBadgeVariants.container.tag,
			ref = ref,
		}),
		{
			Content = React.createElement(View, {
				tag = statusBadgeVariants.content.tag,
				layout = if statusBadgeVariants.content.gap
					then {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, statusBadgeVariants.content.gap),
					}
					else nil,
				LayoutOrder = 1,

				testId = `{result.testId}--content`,
			}, {
				StatusLight = React.createElement(View, {
					tag = statusBadgeVariants.statusLight.tag,
					LayoutOrder = 1,
					testId = `{result.testId}--status-light`,
				}, {
					Dot = React.createElement(View, {
						tag = statusBadgeVariants.dot.tag,
						LayoutOrder = 1,
						testId = `{result.testId}--dot`,
					}),
				}),
				Text = React.createElement(Text, {
					Text = result.text,
					tag = statusBadgeVariants.text.tag,
					textStyle = statusBadgeVariants.text.style,
					LayoutOrder = 2,
					sizeConstraint = {
						MaxSize = Vector2.new(scaledValue, math.huge),
					},
					testId = `{result.testId}--text`,
				}),
			}),
		}
	)
end

return React.memo(React.forwardRef(StatusBadge))