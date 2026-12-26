local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local types = require(PurchasePrompt.types)

local function getInGameItemCartPricingRequestedItems(p)
	if type(p) ~= "table" then
		return nil
	end

	local namespace = p.namespace
	local targetIdentifier = p.targetIdentifier
	if type(namespace) ~= "string" or namespace == "" then
		return nil
	end
	if type(targetIdentifier) ~= "string" or targetIdentifier == "" then
		return nil
	end

	return {
		{
			productIdentifier = {
				namespace = namespace,
				targetIdentifier = targetIdentifier,
			},
		},
	}
end

return getInGameItemCartPricingRequestedItems