local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Enums = Foundation.Enums

local function WearTimePurchaseSubtitleText(props)
	local timedOptionDays = props.timedOptionDays

	local localization = useLocalization({
		timedOptionText = {
			"Feature.Durables.UnifiedBuyModal.Subtitle.TimedOptionText",
			days = timedOptionDays or 0,
		},
		infinite = "Feature.Durables.ItemDetails.WearTimeOptions.Button.Infinite",
	})

	return React.createElement(
		View,
		{ tag = "row auto-xy align-y-center gap-xsmall", LayoutOrder = 2 },
		{
			ClockIcon = if timedOptionDays
				then React.createElement(Icon, {
					LayoutOrder = 1,
					name = Enums.IconName.Clock,
					size = Enums.IconSize.Small,
				})
				else nil,

			DurationText = React.createElement(Text, {
				LayoutOrder = 2,
				Text = if timedOptionDays and timedOptionDays ~= 0
					then localization.timedOptionText
					else localization.infinite,
				tag = "auto-xy text-title-small content-default",
			}),
		}
	)
end

return WearTimePurchaseSubtitleText