local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local FillBehavior = require(Foundation.Enums.FillBehavior)
local InputSize = require(Foundation.Enums.InputSize)
local StatusIndicatorShape = require(Foundation.Enums.StatusIndicatorShape)
local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Constants = require(Foundation.Constants)

local TabItemAccessory = require(script.Parent.TabItemAccessory)
local tabItemAccessory = TabItemAccessory.TabItemAccessory
local resolve = TabItemAccessory.resolve
local useTabItemVariants = require(script.Parent.useTabItemVariants)

local function TabItem(props, ref)
	local tokens = useTokens()

	local v = if props.isActive then tokens.Color.Content.Default else tokens.Color.Content.Emphasis

	local isFill = props.fillBehavior == FillBehavior.Fill

	local tabItemVariants = useTabItemVariants(tokens, props.size, isFill)

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, 0),
			offset = 0,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })

	local resolved, accessory = resolve(props.leading, props.trailing, props.icon, props.indicator)

	return React.createElement(View, {
		tag = tabItemVariants.container.tag,
		GroupTransparency = if props.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
		testId = props.testId,
	}, {
		Interactive = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.fromScale(1, 1),
			onActivated = function()
				props.onActivated(props.id)
			end,
			selection = {
				Selectable = not props.isDisabled,
			},
			cursor = cursor,
			isDisabled = props.isDisabled,
			ref = ref,
		}),
		Content = React.createElement(View, {
			LayoutOrder = 2,
			tag = tabItemVariants.content.tag,
			Size = tabItemVariants.content.Size,
		}, {
			Leading = if resolved
				then React.createElement(tabItemAccessory, {
					accessory = resolved,
					contentStyle = v,
					iconSize = tabItemVariants.icon.size,
					LayoutOrder = 1,
					testId = `{props.testId}--leading`,
				})
				else nil,

			Text = React.createElement(Text, {
				Text = props.text,
				style = v,
				tag = tabItemVariants.text.tag,
				LayoutOrder = 2,
			}),
			Trailing = if accessory
				then React.createElement(tabItemAccessory, {
					accessory = accessory,
					contentStyle = v,
					iconSize = tabItemVariants.icon.size,
					LayoutOrder = 3,
					testId = `{props.testId}--trailing`,
				})
				else nil,
		}),
	})
end

return React.memo(React.forwardRef(TabItem))