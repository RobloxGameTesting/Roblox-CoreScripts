local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local types = require(RobloxSubscriptionPurchaseApp.types)

local function deepEqual(a, b): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end

	for k, value in a do
		if not deepEqual(value, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function isChanged(a, b): boolean
	return not deepEqual(a, b)
end

return { isChanged = isChanged }