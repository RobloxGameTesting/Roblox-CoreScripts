local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local selectProductPrice = require(script.Parent.selectProductPrice)
local types = require(PurchasePrompt.types)

local function selectVIPServerOfferType(p): string
	if p.productInfo.isFreeWithRobloxPlus then
		return "plus_included"
	end
	return selectProductPrice(p) == 0 and "free" or "paid"
end

return selectVIPServerOfferType