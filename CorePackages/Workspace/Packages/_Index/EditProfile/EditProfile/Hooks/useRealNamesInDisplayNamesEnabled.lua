local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

return function()
	return useAppPolicy(function(p)
		return p.getRealNamesInDisplayNamesEnabled()
	end)
end