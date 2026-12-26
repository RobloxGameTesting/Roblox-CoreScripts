local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("CommercePurchaseEnded", function()
	return {}
end)