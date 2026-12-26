local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local UserProfiles = require(parent2.UserProfiles)
local useVerifiedBadge = UserProfiles.Hooks.useVerifiedBadge

local VerifiedBadge = require(parent2.VerifiedBadges.VerifiedBadge)

local FFlagEnableVerifiedBadgeStore = require(parent2.SharedFlags).FFlagEnableVerifiedBadgeStore

local function PlayerVerifiedBadge(props)
	local verifiedBadge
	if FFlagEnableVerifiedBadgeStore then
		verifiedBadge = useVerifiedBadge(props.player)
	else
		verifiedBadge = props.player.HasVerifiedBadge
	end

	if not verifiedBadge then
		return nil
	end

	return React.createElement(VerifiedBadge, { LayoutOrder = props.layoutOrder })
end

return React.memo(PlayerVerifiedBadge)