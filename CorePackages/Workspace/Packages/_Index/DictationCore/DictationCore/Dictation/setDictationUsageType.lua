local function setDictationUsageType(p, flag: boolean, usageType: string?)
	local success = pcall(function()
		p.UsageType = usageType or flag and "continuous" or "dictation"
	end)
	return success
end

return setDictationUsageType