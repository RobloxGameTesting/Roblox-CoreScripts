local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Rodux = PurchasePromptDeps.Rodux

local SetPurchaseOptions = require(PurchasePrompt.Actions.SetPurchaseOptions)
local types = require(PurchasePrompt.types)

local v = {
	shouldSkipOwnershipCheck = false,
	shouldFetchCartPricing = false,
}

local reducer = Rodux.createReducer(v, {
	[SetPurchaseOptions.name] = function(_, p)
		return p.purchaseOptions
	end,
})

return reducer