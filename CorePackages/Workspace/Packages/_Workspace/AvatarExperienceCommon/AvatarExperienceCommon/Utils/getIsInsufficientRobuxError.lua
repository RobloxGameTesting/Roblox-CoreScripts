local HttpService = game:GetService("HttpService")

local PurchaseItemsTypes = require(script.Parent.Parent.Types.PurchaseItemsTypes)

local function getIsInsufficientRobuxError(p)
	local success, result = pcall(function(): boolean
		local decoded = HttpService:JSONDecode(p.Body)

		local message = decoded.message or ""
		return string.find(message, "InsufficientTotalBalance") ~= nil
	end)
	if not success then
		return false
	end
	return result
end

return getIsInsufficientRobuxError