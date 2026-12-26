local parent = script.Parent
local parent2 = parent.Parent
local PolicyProvider = require(parent2.PolicyProvider)

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
return memStorageService