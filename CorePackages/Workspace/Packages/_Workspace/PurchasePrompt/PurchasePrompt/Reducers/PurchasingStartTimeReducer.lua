local parent = script.Parent.Parent

local StartPurchase = require(parent.Actions.StartPurchase)

local function PurchasingStartTimeReducer(value: number?, p)
	value = value or -1

	if p.type == StartPurchase.name then
		return p.purchasingStartTime
	end

	return value
end

return PurchasingStartTimeReducer