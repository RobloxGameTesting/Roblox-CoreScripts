local parent = script.Parent
local parent2 = parent.Parent
local PolicyProvider = require(parent2.PolicyProvider)

local UniversalAppGetPolicy = require(script.Parent.UniversalAppGetPolicy)

local result = PolicyProvider.withGetPolicyImplementation(UniversalAppGetPolicy)

return result