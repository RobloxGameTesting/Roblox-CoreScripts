local function ensureDictationAudio()
	if game.PlaceId ~= 0 then
		return
	end
	pcall(function()
		local SoundService = game:GetService("SoundService")

		local outputDevices = SoundService:GetOutputDevices()
		if type(outputDevices) == "table" and #outputDevices == 0 then
			SoundService:SetSoundEnabled(true)
		end
	end)
end

return ensureDictationAudio