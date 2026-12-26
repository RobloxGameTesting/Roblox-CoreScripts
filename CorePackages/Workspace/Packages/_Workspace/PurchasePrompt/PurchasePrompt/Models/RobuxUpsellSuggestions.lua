local parent = script.Parent.Parent
local RobuxUpsell = require(parent.Models.RobuxUpsell)

local RobuxUpsellSuggestions = {}

function RobuxUpsellSuggestions.new(products)
	return { products = products }
end

function RobuxUpsellSuggestions.fromJson(value)
	local robuxUpsells = {}
	for k, product in pairs(value.products) do
		robuxUpsells[k] = RobuxUpsell.fromJson(product)
	end
	return RobuxUpsellSuggestions.new(robuxUpsells)
end

return RobuxUpsellSuggestions