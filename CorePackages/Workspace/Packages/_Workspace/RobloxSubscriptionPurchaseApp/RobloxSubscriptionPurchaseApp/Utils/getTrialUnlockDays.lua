local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local FIntRobloxPlusTrialDiscountBaseDays = require(RobloxSubscriptionPurchaseApp.Flags.FIntRobloxPlusTrialDiscountBaseDays)

local v = { week = 7, month = 30, year = 365 }

local function periodToDays(y: number, value: string?)
	local v2 = v[string.lower(value or "")] or 30
	return y * v2
end

local function getTrialUnlockDays(p, p2: number?, value: string?)
	local v2
	if p2 ~= nil then
		v2 = p2 * (v[string.lower(value or "")] or v.month)
	else
		v2 = FIntRobloxPlusTrialDiscountBaseDays
	end

	local v3 = if p ~= nil then p.Duration * (v[string.lower(p.PeriodType or "")] or v.month) else 0

	return v2 + v3
end

return getTrialUnlockDays