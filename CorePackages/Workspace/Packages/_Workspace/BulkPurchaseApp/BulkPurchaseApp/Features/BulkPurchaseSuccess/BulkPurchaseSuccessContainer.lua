local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local BulkPurchaseSuccess = require(script.Parent.BulkPurchaseSuccess)
local useBulkPurchaseSuccessProps = require(script.Parent.useBulkPurchaseSuccessProps)

local function BulkPurchaseSuccessContainer()
	local bulkPurchaseSuccessProps = useBulkPurchaseSuccessProps()
	return React.createElement(BulkPurchaseSuccess, bulkPurchaseSuccessProps)
end

return BulkPurchaseSuccessContainer