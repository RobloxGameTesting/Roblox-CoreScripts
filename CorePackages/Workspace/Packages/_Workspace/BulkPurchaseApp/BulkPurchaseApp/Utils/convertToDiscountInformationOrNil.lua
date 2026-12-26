local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)

local function convertToDiscountInformationOrNil(items)
	if type(items) == "table" then
		if next(items) == nil then
			return nil
		end
		return items
	end

	return nil
end

return convertToDiscountInformationOrNil