local currentSuccess

local function isDictationSupported()
	if currentSuccess ~= nil then
		return currentSuccess
	end
	if game:GetService("Players").LocalPlayer == nil then
		return false
	end
	if game.PlaceId == 0 then
		local success, result = pcall(function()
			return game:GetEngineFeature("SpeechToTextOutsideExperience")
		end)
		if not success or result ~= true then
			currentSuccess = false
			return false
		end
	end
	local success, result = pcall(Instance.new, "AudioSpeechToText")
	if success then
		result:Destroy()
	end
	currentSuccess = success
	return success
end

return isDictationSupported