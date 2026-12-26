local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")

local ErrorCodeEnum = require(CommercePurchaseApp.Enums.ErrorCodeEnum)
local Types = require(CommercePurchaseApp.Store.Types)

local function selectErrorCode(p)
	return p.commercePurchaseState.errorCode
end

return selectErrorCode