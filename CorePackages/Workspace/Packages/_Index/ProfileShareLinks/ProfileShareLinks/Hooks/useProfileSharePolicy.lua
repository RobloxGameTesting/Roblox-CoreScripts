local ProfileShareLinks = script:FindFirstAncestor("ProfileShareLinks")
local parent = ProfileShareLinks.Parent
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local ProfileSharePolicyEnum = require(ProfileShareLinks.Enums.ProfileSharePolicyEnum)

return function()
	local appPolicy = useAppPolicy(function(p)
		local profileShareLinkEnabled = p.getProfileShareLinkEnabled()
		local profileCopyLinkEnabled = p.getProfileCopyLinkEnabled()

		if profileShareLinkEnabled then
			return ProfileSharePolicyEnum.Share
		elseif profileCopyLinkEnabled then
			return ProfileSharePolicyEnum.Copy
		end
		return ProfileSharePolicyEnum.Disabled
	end)

	return appPolicy
end