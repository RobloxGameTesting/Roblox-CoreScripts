local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local safelyAccessProperty = require(SceneUnderstanding.safelyAccessProperty)

local function getAudibleVolume(data)
	if not data.IsPlaying then
		return 0
	end

	local result = safelyAccessProperty(UserGameSettings, "MasterVolume", 0)
	local result2 = safelyAccessProperty(data, "RollOffGain", 0)

	local volume = if data.SoundGroup then data.SoundGroup.Volume else 1

	return result * volume * data.Volume * result2
end

return getAudibleVolume