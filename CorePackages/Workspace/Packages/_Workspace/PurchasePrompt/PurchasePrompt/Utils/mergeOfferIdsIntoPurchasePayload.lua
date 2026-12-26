local HttpService = game:GetService("HttpService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local types = require(PurchasePrompt.types)
local FFlagEnableNotificationsBuyModalSurface = require(parent.SharedFlags).FFlagEnableNotificationsBuyModalSurface

local function appendDiscountsToObjectText(text: string, discounts)
	local text2 = string.match(text, "^%s*({.*)}%s*$")
	if text2 == nil then
		return nil
	end
	local success, result = pcall(HttpService.JSONEncode, HttpService, discounts)
	if not success or type(result) ~= "string" then
		return nil
	end
	local text3 = string.match(text2, "^{%s*$") ~= nil and "" or ","

	return text2 .. text3 .. '"discounts":' .. result .. "}"
end

local function mergeOfferIdsIntoPurchasePayload(value: string?, p)
	if p == nil or p.Offers == nil then
		return value
	end

	local discounts = {}
	for _, offer in p.Offers do
		if type(offer) == "table" and type(offer.Id) == "string" and offer.Id ~= "" then
			table.insert(discounts, {
				source = "Offer",
				discountId = offer.Id,
			})
		end
	end
	if #discounts == 0 then
		return value
	end

	local v

	if type(value) ~= "string" or value == "" then
		v = {}
	else
		local success, result = pcall(HttpService.JSONDecode, HttpService, value)
		if not success or type(result) ~= "table" then
			return value
		end

		v = result

		if FFlagEnableNotificationsBuyModalSurface and result.discounts == nil then
			local result2 = appendDiscountsToObjectText(value, discounts)
			if result2 ~= nil then
				return result2
			end
		end
	end

	v.discounts = discounts

	local success, result = pcall(HttpService.JSONEncode, HttpService, v)
	if not success or type(result) ~= "string" then
		return value
	end

	return result
end

return mergeOfferIdsIntoPurchasePayload