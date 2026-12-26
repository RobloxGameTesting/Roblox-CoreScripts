local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local RoactNavigation = require(parent.RoactNavigation)

local function getUpdatedNavigation(p) -- 1 equivalent call inferred from this helper
	local dangerouslyGetParent = p._dangerouslyGetParent()
	return dangerouslyGetParent and p.state and p.state.key and dangerouslyGetParent.getChildNavigation(p.state.key)
		or p
end

return function(p)
	local updatedNavigation = getUpdatedNavigation(p) -- inferred equivalent call
	return RoactNavigation.getActiveChildNavigationOptions(updatedNavigation)
end