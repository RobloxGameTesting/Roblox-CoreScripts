local function disableDictationVoiceDetection(p)
	local success, result = pcall(function(): boolean
		if not game:GetFastFlag("EnableManualVad") then
			return false
		end

		p.DisableVoiceDetection = true
		return true
	end)
	return success and result
end

return disableDictationVoiceDetection