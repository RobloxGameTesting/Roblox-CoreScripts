local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local PlayerBadge = require(Package.Components.Presentation.PlayerBadge)
local PlayerVerifiedBadge = require(Package.Components.Presentation.PlayerVerifiedBadge)

local function PlayerBadgeGroup(props)
	return React.createElement(View, {
		tag = "row align-y-center gap-xsmall auto-xy",
		LayoutOrder = props.layoutOrder,
	}, {
		Badge = React.createElement(PlayerBadge, {
			player = props.player,
			layoutOrder = 1,
		}),
		VerifiedBadge = React.createElement(PlayerVerifiedBadge, {
			player = props.player,
			layoutOrder = 2,
		}),
	})
end

return React.memo(PlayerBadgeGroup)