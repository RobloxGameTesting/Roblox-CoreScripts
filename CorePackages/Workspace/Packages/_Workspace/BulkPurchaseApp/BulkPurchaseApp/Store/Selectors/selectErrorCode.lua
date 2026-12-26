local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local ErrorCodeEnum = require(BulkPurchaseApp.Enums.ErrorCodeEnum)
local Types = require(BulkPurchaseApp.Store.Types)

local function selectErrorCode(p)
	return p.errorCode
end

return selectErrorCode