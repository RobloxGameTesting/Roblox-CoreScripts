local MonetizationPageView = require(script.Parent.MonetizationPageView)

local dict = {
	GamePass = {
		priceRequiredForSale = true,
		regionalPricing = true,
		editableName = true,
		editablePrice = true,
	},

	Subscription = {
		priceRequiredForSale = false,
		regionalPricing = false,
		editableName = false,
		editablePrice = false,
	},
}

local function getProductKindCapabilities(key)
	if key == nil then
		return nil
	end
	return dict[key]
end

return getProductKindCapabilities