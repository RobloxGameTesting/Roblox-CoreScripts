local cartPricingResponseLineItem = require(script.Parent.cartPricingResponseLineItem)

local function aggregateCartPricingForMultiItem(p)
	if type(p) ~= "table" then
		return nil
	end
	local errors = p.errors
	if type(errors) == "table" and next(errors) ~= nil then
		return nil
	end
	local items = p.items
	if type(items) ~= "table" or next(items) == nil then
		return nil
	end

	local subtotalRobux = 0
	local totalRobux = 0
	for _, item in ipairs(items) do
		local cartLineSalePriceInRobux = cartPricingResponseLineItem.getCartLineSalePriceInRobux(item)
		if cartLineSalePriceInRobux == nil then
			return nil
		end
		subtotalRobux += cartPricingResponseLineItem.getCartLineRegularPriceInRobux(item, cartLineSalePriceInRobux)
		totalRobux += cartLineSalePriceInRobux
	end

	local savingsRobux = subtotalRobux - totalRobux
	if savingsRobux <= 0 then
		return nil
	end

	return {
		subtotalRobux = subtotalRobux,
		totalRobux = totalRobux,
		savingsRobux = savingsRobux,
		itemCount = #items,
	}
end

return aggregateCartPricingForMultiItem