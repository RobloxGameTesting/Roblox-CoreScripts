local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)

local function selectOrderRequest(p)
	return p.orderRequest
end

return selectOrderRequest