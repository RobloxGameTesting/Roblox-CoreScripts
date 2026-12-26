local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local AvatarScreenProperties = require(AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties)

local function getActiveAvatarScreen(p)
	if not p then
		return nil
	end
	local v = p
	while v and v.routes do
		local route = v.routes[v.index]
		if route == nil or not AvatarScreenProperties[route.routeName] then
			break
		end
		v = route
	end
	return v
end

return getActiveAvatarScreen