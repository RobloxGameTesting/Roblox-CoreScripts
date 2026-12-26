local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local PolicyProvider = require(parent.PolicyProvider)

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")

return function()
	return memStorageService.read()
end