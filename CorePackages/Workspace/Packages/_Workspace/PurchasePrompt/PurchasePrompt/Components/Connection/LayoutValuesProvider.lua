local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local LayoutValues = require(PurchasePrompt.Services.LayoutValues)

local LayoutValuesContext = require(script.Parent.LayoutValuesContext)

return function(p)
	local layoutValues = LayoutValues.new(p.isTenFootInterface)
	return Roact.createElement(
		LayoutValuesContext.Provider,
		{ value = layoutValues.layout },
		Roact.oneChild(p[Roact.Children])
	)
end