local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function EditComponentRow(props)
	local tokens = useTokens()
	local text = string.gsub(props.currentValue, "\n", " ")

	return React.createElement(View, {
		tag = "row size-full-1100 padding-medium align-y-center flex-x-between gap-medium",
		LayoutOrder = props.layoutOrder,
		onActivated = props.onActivated,
		ref = props.forwardRef,
	}, {
		TitleText = React.createElement(Text, {
			tag = "text-title-medium content-emphasis auto-xy",
			Text = props.label,
			LayoutOrder = 1,
		}),
		EditButton = if props.shouldShimmer
			then React.createElement(Skeleton, {
				LayoutOrder = 3,
				Size = UDim2.new(0.3, 0, 0, tokens.Size.Size_400),
				radius = Radius.Medium,
			})
			else React.createElement(
				View,
				{ tag = "row size-0-full fill align-y-center align-x-right gap-xsmall", LayoutOrder = 2 },
				{
					CurrentText = React.createElement(
						View,
						{ tag = "row size-0-full fill align-y-center align-x-right", LayoutOrder = 1 },
						{
							React.createElement(Text, {
								tag = "text-body-small text-truncate-end size-0-full auto-x",
								Text = text,
							}),
						}
					),
					EditIcon = React.createElement(Icon, {
						name = IconName.ChevronLargeRight,
						size = IconSize.Medium,
						LayoutOrder = 2,
					}),
				}
			),
	})
end

return EditComponentRow