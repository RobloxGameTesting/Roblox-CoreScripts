local CorePackages = game:GetService("CorePackages")
local PolicyProvider = require(CorePackages.Packages.PolicyProvider)

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
local TrustAndSafetyAppPolicy = PolicyProvider.withGetPolicyImplementation(memStorageService)

function TrustAndSafetyAppPolicy:Mapper()
	return {}
end

return TrustAndSafetyAppPolicy