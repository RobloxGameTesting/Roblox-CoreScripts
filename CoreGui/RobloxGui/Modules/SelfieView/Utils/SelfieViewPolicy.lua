local CorePackages = game:GetService("CorePackages")
local PolicyProvider = require(CorePackages.Packages.PolicyProvider)

local policyImplementation = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
local SelfieViewPolicy = PolicyProvider.withGetPolicyImplementation(policyImplementation)

function SelfieViewPolicy.Mapper(p)
	return {
		eligibleForSelfieViewFeature = function()
			return p.EligibleForSelfieViewFeature or false
		end,
	}
end

SelfieViewPolicy.PolicyImplementation = policyImplementation

return SelfieViewPolicy