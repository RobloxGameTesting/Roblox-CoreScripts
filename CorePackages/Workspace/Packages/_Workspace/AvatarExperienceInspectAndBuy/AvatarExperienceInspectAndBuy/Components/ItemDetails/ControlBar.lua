local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Badge = require(AvatarExperienceInspectAndBuy.Components.Common.Badge)
local Enums = Foundation.Enums

local function ControlBar(props)
	return React.createElement(Foundation.View, {
		tag = "auto-xy row align-x-left align-y-center gap-small",
		LayoutOrder = props.LayoutOrder,
	}, {
		FavoritesBadge = React.createElement(Badge, {
			icon = Enums.IconName.Star,
			iconVariant = props.favoritesBadge.iconVariant,
			text = props.favoritesBadge.text,
			onActivated = props.favoritesBadge.onActivated,
			LayoutOrder = 1,
		}),
		TryOnBadge = if props.tryOnBadge
			then React.createElement(Badge, {
				icon = Enums.IconName.MirrorStanding,
				iconVariant = props.tryOnBadge.iconVariant,
				text = props.tryOnBadge.text,
				onActivated = props.tryOnBadge.onActivated,
				LayoutOrder = 2,
			})
			else nil,
	})
end

return ControlBar