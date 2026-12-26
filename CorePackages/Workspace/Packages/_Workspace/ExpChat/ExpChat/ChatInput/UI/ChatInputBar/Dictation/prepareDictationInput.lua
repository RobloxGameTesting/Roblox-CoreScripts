local function prepareDictationInput(input)
	local success, result = pcall(function(): boolean
		if not game:GetFastFlag("EnableManualVad") then
			return false
		end

		input.VoiceDetectedOverride = true
		return true
	end)
	return success and result
end

return prepareDictationInput