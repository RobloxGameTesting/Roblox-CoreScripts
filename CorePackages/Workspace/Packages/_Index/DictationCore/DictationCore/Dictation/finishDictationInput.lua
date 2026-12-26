local function finishDictationInput(state)
	if state == nil then
		return false
	end

	local success, result = pcall(function(): boolean
		if not game:GetFastFlag("EnableManualVad") then
			return false
		end

		state.VoiceDetectedOverride = false
		state.DisableVoiceDetection = true
		return true
	end)
	return success and result
end

return finishDictationInput