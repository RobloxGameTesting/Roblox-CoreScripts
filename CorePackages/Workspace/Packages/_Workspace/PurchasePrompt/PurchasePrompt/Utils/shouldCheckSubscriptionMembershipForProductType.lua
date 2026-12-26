local text = game:DefineFastString("PriceChangedSubscriptionMembershipCheckProductTypes", "")

local function shouldCheckSubscriptionMembershipForProductType(p: string?): boolean
	if p == nil or text == "" then
		return false
	end

	for match in string.gmatch(text, "[^,]+") do
		local text2 = match:gsub("^%s+", ""):gsub("%s+$", "")
		if text2 ~= "" and text2 == p then
			return true
		end
	end

	return false
end

return shouldCheckSubscriptionMembershipForProductType