local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local BulkPurchaseRequest = require(script.Parent.BulkPurchaseRequest)
local useBulkPurchaseRequestProps = require(script.Parent.useBulkPurchaseRequestProps)

local function BulkPurchaseRequestContainer()
	local bulkPurchaseRequestProps = useBulkPurchaseRequestProps()
	return React.createElement(BulkPurchaseRequest, bulkPurchaseRequestProps)
end

return BulkPurchaseRequestContainer