local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function TopBarChip(props)
	local tokens = useTokens()
	local thicker = math.floor(tokens.Stroke.Thicker)
	local isEmphasis = props.isEmphasis == true

	return React.createElement(View, {
		tag = {
			["row align-x-center align-y-center shrink size-0-1000 auto-x radius-circle clip bg-system-emphasis"] = isEmphasis,
			["row align-x-center align-y-center shrink size-0-1000 auto-x radius-circle clip bg-over-media-300"] = not isEmphasis,
		},
		onActivated = props.onActivated,
		onStateChanged = props.onStateChanged,
		isDisabled = props.isDisabled,
		GroupTransparency = if props.isDisabled then 0.5 else 0,
		selection = {
			Selectable = props.isDisabled ~= true,
		},
		LayoutOrder = props.LayoutOrder,
		ref = props.chipRef,
		testId = props.testId,
		sizeConstraint = if props.maxWidth ~= nil then { MaxSize = Vector2.new(props.maxWidth, math.huge) } else nil,
		cursor = {
			radius = UDim.new(0, tokens.Radius.Circle),
			offset = thicker * 2,
			borderWidth = thicker,
		},
	}, {
		Leading = React.createElement(View, {
			tag = "auto-xy",
			LayoutOrder = 1,
			padding = {
				left = UDim.new(0, tokens.Size.Size_250),
			},
		}, {
			ImagePlate = React.createElement(
				View,
				{ tag = "size-600 radius-circle clip bg-shift-200" },
				{
					Image = React.createElement(Image, {
						Image = props.image,
						tag = "size-full",
						testId = if props.testId ~= nil then `{props.testId}--image` else nil,
					}),
				}
			),
		}),
		Label = React.createElement(Text, {
			Text = props.text,
			LayoutOrder = 2,
			tag = {
				["shrink size-0-full auto-x text-label-large text-no-wrap text-align-x-center text-align-y-center text-truncate-end content-action-emphasis"] = isEmphasis,
				["shrink size-0-full auto-x text-label-large text-no-wrap text-align-x-center text-align-y-center text-truncate-end content-action-standard"] = not isEmphasis,
			},
			padding = {
				left = UDim.new(0, tokens.Padding.Small),
				right = UDim.new(0, tokens.Padding.Large),
			},
		}),
	})
end

return TopBarChip