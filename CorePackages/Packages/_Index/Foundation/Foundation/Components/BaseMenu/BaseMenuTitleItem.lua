local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useTokens = require(Foundation.Providers.Style.useTokens)

local withCommonProps = require(Foundation.Utility.withCommonProps)

local ControlState = require(Foundation.Enums.ControlState)

local InputSize = require(Foundation.Enums.InputSize)

local useBaseMenuItemVariants = require(script.Parent.useBaseMenuItemVariants)

local function BaseMenuTitleItem(props, ref)
	local tokens = useTokens()

	local baseMenuItemVariants = useBaseMenuItemVariants(tokens, props.size, false)
	local menuHasCheck = props.menuHasCheck == true

	local offset
	if menuHasCheck then
		offset = (baseMenuItemVariants.container.paddingLeftWithCheck or 0)
			+ (baseMenuItemVariants.title.checkColumnWidth or 0)
	else
		offset = baseMenuItemVariants.container.paddingLeftWithoutCheck or 0
	end
	local paddingRight = baseMenuItemVariants.container.paddingRight or 0

	return React.createElement(
		View,
		withCommonProps(props, {
			tag = `row align-y-center {baseMenuItemVariants.container.tag}`,
			padding = {
				left = UDim.new(0, offset),
				right = UDim.new(0, paddingRight),
			},
			ref = ref,
		}),
		React.createElement(Text, {
			Text = props.text,
			tag = baseMenuItemVariants.title.tag,
		})
	)
end

return React.memo(React.forwardRef(BaseMenuTitleItem))