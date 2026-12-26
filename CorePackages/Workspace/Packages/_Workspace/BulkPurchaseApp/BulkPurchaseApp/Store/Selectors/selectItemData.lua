local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)

local function selectItemData(p)
	return p.itemData or {}
end

return selectItemData