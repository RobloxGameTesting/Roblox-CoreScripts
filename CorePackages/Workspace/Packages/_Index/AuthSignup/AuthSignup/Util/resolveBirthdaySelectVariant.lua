local function getManualSelectVariant(p: number, value: number?): number -- 1 equivalent call inferred from this helper
	if p >= 0 then
		return p
	end
	return value or 0
end

local function resolveBirthdaySelectVariant(flag: boolean, p: number, value: number?, value2: number?): boolean
	local manualSelectVariant = getManualSelectVariant(p, value) -- inferred equivalent call
	local v = value2 or 1

	return flag and manualSelectVariant >= v
end

return resolveBirthdaySelectVariant