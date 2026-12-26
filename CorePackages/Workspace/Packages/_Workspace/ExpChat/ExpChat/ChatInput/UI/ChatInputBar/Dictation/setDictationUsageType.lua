local function setDictationUsageType(p, dictationUsageType: boolean)
	local success = pcall(function()
		p.UsageType = dictationUsageType and "continuous" or "dictation"
	end)
	return success
end

return setDictationUsageType