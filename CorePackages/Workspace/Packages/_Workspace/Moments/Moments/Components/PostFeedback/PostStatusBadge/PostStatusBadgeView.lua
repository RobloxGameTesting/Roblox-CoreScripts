local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FoundationProvider = Foundation.FoundationProvider
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local ColorMode = Foundation.Enums.ColorMode
local IconSize = Foundation.Enums.IconSize

local function PillIcon(props)
	local tokens = useTokens()
	return React.createElement(Icon, {
		LayoutOrder = 1,
		name = props.name,
		size = IconSize.XSmall,
		style = tokens.Color.Content.Emphasis,
		testId = "moments-post-status-badge-icon",
	})
end

local function PostStatusBadgeView(props)
	return React.createElement(View, {
		tag = "row position-top-left anchor-top-left size-full-0 auto-y padding-small",
		ZIndex = props.ZIndex,
		testId = "moments-post-status-badge",
	}, {
		DarkScope = React.createElement(FoundationProvider, { colorMode = ColorMode.Dark }, {
			Pill = React.createElement(
				View,
				{
					tag = "row align-y-center shrink gap-xsmall size-0-600 auto-x padding-x-small radius-circle bg-over-media-300",
				},
				{
					Icon = if props.icon ~= nil then React.createElement(PillIcon, { name = props.icon }) else nil,
					Label = React.createElement(Text, {
						LayoutOrder = 2,
						tag = "shrink auto-xy text-caption-medium text-no-wrap text-truncate-end content-emphasis",
						Text = props.label,
					}),
				}
			),
		}),
	})
end

return PostStatusBadgeView