local set = { week = true }

local function isSupportedTrialPeriodType(text: string?): boolean
	if text == nil then
		return false
	end
	return set[string.lower(text)] == true
end

return isSupportedTrialPeriodType