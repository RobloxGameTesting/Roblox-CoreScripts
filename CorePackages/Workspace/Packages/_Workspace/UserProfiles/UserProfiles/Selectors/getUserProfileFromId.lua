local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local Cryo = require(parent.Cryo)

return function(p, p2)
	local key = Cryo.List.findWhere(p.userProfiles, function(userProfile, _)
		return userProfile.id == tostring(p2)
	end)

	return p.userProfiles[key] or {}
end