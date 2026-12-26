local UniversalAppPolicy = script:FindFirstAncestor("UniversalAppPolicy")
local parent = UniversalAppPolicy.Parent

local Signals = require(parent.Signals)

local createAppPolicyStore = require(script.createAppPolicyStore)

return Signals.createComputed(createAppPolicyStore)