local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage

local function getLuaAppsNavigator(p): boolean
	local dangerouslyGetParent = p._dangerouslyGetParent()

	if dangerouslyGetParent then
		local dangerouslyGetParent2 = dangerouslyGetParent._dangerouslyGetParent()

		if dangerouslyGetParent2 then
			return dangerouslyGetParent2.state.routeName == AppPage.CoHubMyConnections
		end
	end
	return false
end

return getLuaAppsNavigator