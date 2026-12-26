local ExperienceLoadingScript = script:FindFirstAncestor("ExperienceLoadingScript")
local parent = ExperienceLoadingScript.Parent

local CachedPolicyService = require(parent.CachedPolicyService)
local SetIsSubjectToChinaPolicies = require(ExperienceLoadingScript.Actions.SetIsSubjectToChinaPolicies)

return function()
	return function(object)
		coroutine.wrap(function()
			local isSubjectToChinaPolicies = CachedPolicyService:IsSubjectToChinaPolicies()
			object:dispatch(SetIsSubjectToChinaPolicies(isSubjectToChinaPolicies))
		end)()
	end
end