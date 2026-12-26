local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("BulkPurchaseEnded", function()
	return {}
end)