local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Enums = Foundation.Enums
local IconSize = Enums.IconSize

local function Badge(props)
	local tokens = useTokens()

	return React.createElement(Foundation.View, {
		tag = "auto-xy row align-x-center align-y-center bg-surface-300 radius-circle padding-small gap-xsmall",
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Text = "",
		onActivated = props.onActivated,
	}, {
		Icon = React.createElement(Foundation.Icon, {
			name = props.icon,
			variant = props.iconVariant,
			size = IconSize.Medium,
			style = tokens.Color.Content.Default,
			LayoutOrder = 1,
		}),
		Text = if props.text
			then React.createElement(Foundation.Text, {
				tag = "text-caption-large content-emphasis text-align-x-left auto-xy text-truncate-none",
				Text = props.text,
				textStyle = tokens.Color.Content.Default,
				LayoutOrder = 2,
			})
			else nil,
	})
end

return Badge