local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent
local React = require(parent.React)

local dict = {
	["IAPExperience.PurchasePrompt.Label.BlackbirdDiscount"] = "Sit amet ({discountPercentage}% elit)",
	["IAPExperience.PurchasePrompt.Label.BlackbirdDiscountNoPercent"] = "Sit amet",
	["IAPExperience.PurchasePrompt.Label.GenericDiscount"] = "... ({discountPercentage}% elit)",
	["IAPExperience.PurchasePrompt.Label.GenericDiscountNoPercent"] = "...",
	["IAPExperience.PurchasePrompt.Label.BlackbirdSummary"] = "Lorem {robuxIcon} {savingsAmount} ipsum dolor",
	["IAPExperience.PurchasePrompt.Label.Subtotal"] = "Subtotal",
	["IAPExperience.PurchasePrompt.Label.SubtotalWithItemCount"] = "Subtotal ({itemCount} items)",
	["IAPExperience.PurchasePrompt.Label.Total"] = "Total",
}

local function usePlaceholderLocalization(items)
	return React.useMemo(function()
		local texts = {}
		for k, item in pairs(items) do
			local v = if typeof(item) == "table" then item[1] else item
			local text = dict[v] or v
			if typeof(item) == "table" then
				for k2, v2 in pairs(item) do
					if typeof(k2) == "string" then
						text = string.gsub(text, "{" .. k2 .. "}", function()
							return tostring(v2)
						end)
					end
				end
			end
			texts[k] = text
		end
		return texts
	end, { items })
end

return usePlaceholderLocalization