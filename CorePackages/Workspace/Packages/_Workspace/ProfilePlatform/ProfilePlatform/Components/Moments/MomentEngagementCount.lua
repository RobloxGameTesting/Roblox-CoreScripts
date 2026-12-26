local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useAbbreviatedNumberLocalization = require(parent.Localization).Hooks.useAbbreviatedNumberLocalization

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local useTokens = Foundation.Hooks.useTokens

local function MomentEngagementCount(props)
	local text = useAbbreviatedNumberLocalization(props.count or 0)
	local tokens = useTokens()
	local onMedia = props.onMedia == true
	local white_100 = if onMedia then tokens.Color.Extended.White.White_100 else nil

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "row align-x-left align-y-center gap-xxsmall auto-xy",
	}, {
		Glyph = React.createElement(Icon, {
			LayoutOrder = 1,
			name = props.icon,
			size = IconSize.XSmall,
			variant = if onMedia then IconVariant.Filled else nil,
			style = white_100,
		}),
		Count = React.createElement(Text, {
			LayoutOrder = 2,
			tag = {
				["auto-xy text-body-small"] = true,
				["content-default"] = not onMedia,
			},
			textStyle = white_100,
			Text = text or "",
		}),
	})
end

return MomentEngagementCount