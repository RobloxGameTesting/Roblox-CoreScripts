local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local PolicyProvider = PurchasePromptDeps.PolicyProvider

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
local PurchasePromptPolicy = PolicyProvider.withGetPolicyImplementation(memStorageService)

function PurchasePromptPolicy:Mapper()
	return {}
end

return PurchasePromptPolicy