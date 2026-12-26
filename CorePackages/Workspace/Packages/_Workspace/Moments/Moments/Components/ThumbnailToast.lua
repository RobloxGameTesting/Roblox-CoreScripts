local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Button = Foundation.Button
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local function ThumbnailToast(props)
	local flag = props.text ~= nil and props.text ~= ""

	local children = {}
	local actions = props.actions or {}
	local len = math.min(#actions, 2)
	for i = 1, len do
		local action = actions[i]
		children[`Action{i}`] = React.createElement(Button, {
			text = action.text,
			onActivated = action.onActivated,
			variant = ButtonVariant.Standard,
			size = InputSize.Medium,
			fillBehavior = FillBehavior.Fill,
			LayoutOrder = len - i,
		})
	end

	return React.createElement(View, {
		Size = UDim2.new(props.width, UDim.new()),
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-small auto-y padding-medium radius-medium bg-over-media-0",
		testId = "--moments-thumbnail-toast",
	}, {
		Summary = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row gap-small align-y-top size-full-0 auto-y" },
			{
				Thumbnail = React.createElement(Image, {
					LayoutOrder = 1,
					Image = props.thumbnail,
					ScaleType = Enum.ScaleType.Crop,
					tag = "size-1200-1200 radius-small bg-shift-200",
					testId = "--moments-thumbnail-toast--thumbnail",
				}),
				Content = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "fill auto-y col gap-xxsmall" },
					{
						Header = React.createElement(Text, {
							LayoutOrder = 1,
							Text = props.title,
							tag = "size-full-0 auto-y text-title-small text-align-x-left text-truncate-end content-emphasis",
						}),
						Body = if flag
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = props.text,
								tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
							})
							else nil,
					}
				),
			}
		),

		Actions = if len > 0
			then React.createElement(
				View,
				{ LayoutOrder = 2, tag = "row gap-small size-full-0 auto-y" },
				children
			)
			else nil,
	})
end

return ThumbnailToast