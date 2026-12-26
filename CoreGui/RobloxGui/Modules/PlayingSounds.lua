local CoreGui = game:GetService("CoreGui")
local GetFFlagSoundTelemetryOsClock = require(CoreGui.RobloxGui.Modules.Flags.GetFFlagSoundTelemetryOsClock)

local PlayingSounds = {}
PlayingSounds.__index = PlayingSounds

function PlayingSounds.new(aggregatedData)
	local self = {}
	setmetatable(self, PlayingSounds)
	self.aggregatedData = aggregatedData
	self.sounds = {}
	return self
end

function PlayingSounds:addSound(key: string, key2: string)
	local sound = self.sounds[key]

	if sound == nil then
		if GetFFlagSoundTelemetryOsClock() then
			self.sounds[key] = { count = 0, starttime = os.clock(), maxLoopCount = 1, instances = {} }
		else
			self.sounds[key] = { count = 0, starttime = os.time(), maxLoopCount = 1, instances = {} }
		end
		sound = self.sounds[key]
	end

	if sound.instances[key2] == nil then
		sound.instances[key2] = 1
		sound.count += 1
	end
end

function PlayingSounds:removeSound(key: string, key2: string)
	local sound = self.sounds[key]

	if sound == nil then
		return
	end

	if sound.instances[key2] then
		sound.instances[key2] = nil
		sound.count -= 1
	end

	if sound.count == 0 then
		if GetFFlagSoundTelemetryOsClock() then
			self.aggregatedData:addPlay(key, math.round(os.clock() - sound.starttime), sound.maxLoopCount)
		else
			self.aggregatedData:addPlay(key, os.time() - sound.starttime, sound.maxLoopCount)
		end

		self.sounds[key] = nil
	end
end

function PlayingSounds:loopSound(key: string, key2: string)
	local sound = self.sounds[key]
	if sound == nil or sound.instances[key2] == nil then
		return
	end
	sound.instances[key2] += 1
	sound.maxLoopCount = math.max(sound.maxLoopCount, sound.instances[key2])
end

return PlayingSounds