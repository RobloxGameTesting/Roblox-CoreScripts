local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local function CompatibilityHelperTextView(props)
	return React.createElement(Foundation.View, {
		tag = "row gap-small size-full-0 auto-y padding-x-xlarge padding-y-small",
		LayoutOrder = props.LayoutOrder,
		testId = "avatar-workshop-compatibility-helper-text",
	}, {
		Icon = React.createElement(Foundation.Icon, {
			tag = "content-emphasis",
			name = IconName.CircleI,
			size = IconSize.Small,
			LayoutOrder = 1,
		}),
		Body = React.createElement(
			Foundation.View,
			{ tag = "col fill size-0-0 auto-y padding-right-medium", LayoutOrder = 2 },
			{
				Message = React.createElement(Foundation.Text, {
					tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-left content-default",
					Text = props.message,
					RichText = true,
					stateLayer = { affordance = StateLayerAffordance.None },
					onActivated = props.onViewDetails,
					testId = "avatar-workshop-compatibility-view-details",
					LayoutOrder = 1,
				}),
			}
		),
	})
end

return CompatibilityHelperTextView