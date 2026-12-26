local ProductPurchaseSurface = require(script.Parent.Parent.Enums.ProductPurchaseSurface)

local function getTTIEventName(p)
	return "PurchaseStarted_" .. p
end

return getTTIEventName