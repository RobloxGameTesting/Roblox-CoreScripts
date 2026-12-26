local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function TwoPanelLabelWithDivider(props)
	return React.createElement(Foundation.View, {
		tag = "auto-y size-full-0 padding-top-medium col align-x-left align-y-top gap-small",
		LayoutOrder = props.LayoutOrder,
	}, {
		LabelContainer = React.createElement(
			Foundation.View,
			{ tag = "auto-y size-full-0 row align-x-center align-y-center gap-small flex-x-between", LayoutOrder = 1 },
			{
				LeftLabel = React.createElement(Foundation.Text, {
					LayoutOrder = 1,
					tag = "auto-xy text-title-medium content-default text-align-x-left",
					Text = props.labelProps.leftLabel,
				}),
				RightLabel = if type(props.labelProps.rightLabel) == "string"
					then React.createElement(Foundation.Text, {
						LayoutOrder = 2,
						tag = "auto-xy text-title-medium content-default text-align-x-right",
						Text = props.labelProps.rightLabel,
					})
					else props.labelProps.rightLabel,
			}
		),
		Divider = if props.showDivider
			then React.createElement(Foundation.Divider, {
				LayoutOrder = 2,
				Orientation = Enum.FillDirection.Horizontal,
				Size = UDim2.new(1, 0, 0, 1),
			})
			else nil,
	})
end

return TwoPanelLabelWithDivider