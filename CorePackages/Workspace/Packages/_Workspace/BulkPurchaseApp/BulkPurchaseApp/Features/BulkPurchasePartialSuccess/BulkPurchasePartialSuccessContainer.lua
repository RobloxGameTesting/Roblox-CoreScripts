local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local BulkPurchasePartialSuccess = require(script.Parent.BulkPurchasePartialSuccess)
local useBulkPurchasePartialSuccessProps = require(script.Parent.useBulkPurchasePartialSuccessProps)

local function BulkPurchasePartialSuccessContainer()
	local bulkPurchasePartialSuccessProps = useBulkPurchasePartialSuccessProps()
	return React.createElement(BulkPurchasePartialSuccess, bulkPurchasePartialSuccessProps)
end

return BulkPurchasePartialSuccessContainer