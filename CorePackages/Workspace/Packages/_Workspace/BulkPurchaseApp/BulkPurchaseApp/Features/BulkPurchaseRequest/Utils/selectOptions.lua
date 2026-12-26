local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)

local function selectOptions(p)
	return p.options
end

return selectOptions