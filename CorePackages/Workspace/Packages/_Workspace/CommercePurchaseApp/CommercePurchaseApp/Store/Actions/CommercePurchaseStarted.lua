local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("CommercePurchaseStarted", function(commerceProductId: string)
	return { commerceProductId = commerceProductId }
end)