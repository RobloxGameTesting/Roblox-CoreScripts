local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local BulkPurchaseError = require(script.Parent.BulkPurchaseError)
local useBulkPurchaseErrorProps = require(script.Parent.useBulkPurchaseErrorProps)

local function BulkPurchaseErrorContainer()
	local bulkPurchaseErrorProps = useBulkPurchaseErrorProps()
	return React.createElement(BulkPurchaseError, bulkPurchaseErrorProps)
end

return BulkPurchaseErrorContainer