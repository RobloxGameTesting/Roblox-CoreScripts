local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useLocalization = Localization.Hooks.useLocalization

local function PresetAvatarsBanner(props)
	local localization = useLocalization({ message = "Feature.AvatarWorkshop.Message.UsesPresetAvatars" })

	return React.createElement(Foundation.View, {
		tag = "row align-y-center gap-small size-full-0 auto-y padding-medium radius-medium bg-surface-200",
		LayoutOrder = props.LayoutOrder,
		testId = "avatar-workshop-preset-avatars-banner",
	}, {
		Icon = React.createElement(Foundation.Icon, {
			tag = "content-emphasis",
			name = IconName.CircleI,
			size = IconSize.Small,
			LayoutOrder = 1,
		}),
		Text = React.createElement(Foundation.Text, {
			tag = "fill size-0-0 auto-y text-body-small text-wrap text-align-x-left content-emphasis",
			Text = localization.message,
			LayoutOrder = 2,
		}),
	})
end

return PresetAvatarsBanner