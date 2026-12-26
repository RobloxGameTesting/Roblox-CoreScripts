local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("BulkPurchaseStarted", function(balance: number)
	return { balance = balance }
end)