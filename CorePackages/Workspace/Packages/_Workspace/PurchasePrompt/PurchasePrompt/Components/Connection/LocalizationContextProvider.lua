local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local LocalizationContext = require(script.Parent.LocalizationContext)

return function(p)
	return Roact.createElement(
		LocalizationContext.Provider,
		{ value = p.localizationContext },
		Roact.oneChild(p[Roact.Children])
	)
end