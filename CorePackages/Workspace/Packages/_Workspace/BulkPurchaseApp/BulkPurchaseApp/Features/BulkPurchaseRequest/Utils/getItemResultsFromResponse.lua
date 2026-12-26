local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)
local filterPurchasableItems = require(script.Parent.filterPurchasableItems)
local getLineItemsFromPurchaseResponse = require(script.Parent.getLineItemsFromPurchaseResponse)
local lineItemToStatus = require(script.Parent.lineItemToStatus)

local function getItemResultsFromResponse(p, p2)
	local filteredPurchasableItems = filterPurchasableItems(p2)
	local lineItems = getLineItemsFromPurchaseResponse(p)

	local itemResults = {}
	for k, filteredPurchasableItem in filteredPurchasableItems do
		local lineItem = lineItems[k]
		if lineItem then
			itemResults[filteredPurchasableItem.id] = lineItemToStatus(lineItem)
		end
	end
	return itemResults
end

return getItemResultsFromResponse