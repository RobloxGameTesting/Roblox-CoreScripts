local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("CommercePurchaseCheckout", function(checkoutSessionId: string)
	return { checkoutSessionId = checkoutSessionId }
end)