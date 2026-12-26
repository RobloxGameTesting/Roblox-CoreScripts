local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local safelyAccessProperty = require(SceneUnderstanding.safelyAccessProperty)
local getOutputWires = require(SceneUnderstanding.wiring.getOutputWires)
local types = require(SceneUnderstanding.wiring.types)
local toWirableInstance = require(SceneUnderstanding.wiring.toWirableInstance)

local function calculateSoundPotentialAudibility(sound) -- 1 equivalent call inferred from this helper
	if not sound.IsPlaying then
		return 0
	end

	local result = safelyAccessProperty(sound, "RollOffGain", 0)

	local volume = if sound.SoundGroup then sound.SoundGroup.Volume else 1

	if result < 1 then
		result /= 10
	end

	return volume * sound.Volume * result
end

local function getOutputsOf(audioEmitter)
	if typeof(audioEmitter) == "Instance" and audioEmitter:IsA("AudioEmitter") then
		return (audioEmitter:GetInteractingListeners())
	end

	local wirableInstances = {}

	for _, outputWire in getOutputWires(audioEmitter) do
		local wirableInstance = toWirableInstance(outputWire.TargetInstance)
		if wirableInstance then
			table.insert(wirableInstances, wirableInstance)
		end
	end

	return wirableInstances
end

local function getAudibilityMultiplierFor(object) -- 1 equivalent call inferred from this helper
	local audibilityMultiplier = 0
	for _, interactingListener in object:GetInteractingListeners() do
		audibilityMultiplier += interactingListener:GetAudibilityFor(object)
	end
	return audibilityMultiplier
end

local function getAudibilityOf(instance, options)
	local options2 = options or {}
	if options2[instance] then
		return 0
	end

	options2[instance] = true
	local v = 1
	if typeof(instance) == "Instance" then
		if instance:IsA("AudioPlayer") or instance:IsA("AudioFader") then
			v = instance.Volume
		elseif instance:IsA("AudioEmitter") then
			v = getAudibilityMultiplierFor(instance) -- inferred equivalent call
		elseif instance:IsA("AudioDeviceOutput") then
			return 1
		end
	end

	local sum = 0
	for _, instance2 in getOutputsOf(instance) do
		sum += v * getAudibilityOf(instance2, options2)
	end
	return sum
end

local function calculatePotentialAudibility(sound)
	local result = safelyAccessProperty(UserGameSettings, "MasterVolume", 0)

	local v
	if sound:IsA("Sound") then
		v = calculateSoundPotentialAudibility(sound) -- inferred equivalent call
	else
		v = getAudibilityOf(sound)
	end

	return result * v
end

return calculatePotentialAudibility