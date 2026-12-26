local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local selectRobuxSpent = require(BulkPurchaseApp.Store.Selectors.selectRobuxSpent)
local selectResultItems = require(BulkPurchaseApp.Store.Selectors.selectResultItems)
local Types = require(BulkPurchaseApp.Store.Types)

local function selectPurchaseResults(player)
	return {
		RobuxSpent = selectRobuxSpent(player),
		Items = selectResultItems(player),
	}
end

return selectPurchaseResults