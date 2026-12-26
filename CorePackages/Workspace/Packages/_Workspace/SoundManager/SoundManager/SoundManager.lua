local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local RobloxGui = CoreGui.RobloxGui
local parent = script.Parent
local parent2 = parent.Parent
local Cryo = require(parent2.Cryo)
local Lumberyak = require(parent2.Lumberyak)
local logger = Lumberyak.Logger.new(nil, "SoundManager")
local Sounds = require(script.Parent.Sounds)
local SoundEffects = require(script.Parent.SoundEffects)
local SoundGroups = require(script.Parent.SoundGroups)

local SoundManager = {}

SoundManager.__index = SoundManager

local v = {
	Looped = false,
	PlaybackSpeed = 1,
	Volume = 1,
	FadeInTime = nil,
	FadeOutTime = nil,
	SoundEffects = nil,
}

local connections = {}

local function fadeVolume(sound, time: number, volume: number, key: string)
	if time < 0 then
		error(key .. " cannot have a negative fadeIn/fadeOut time.")
	end

	local difference = volume - sound.Volume
	local ratio = difference / time

	local function onHeartBeat(dt)
		local product = ratio * dt
		local volume2 = sound.Volume + product

		if volume2 <= 0 then
			sound.Volume = 0
			sound:Stop()
			connections[sound.SoundId]:Disconnect()
		elseif volume2 >= volume then
			sound.Volume = volume
			connections[sound.SoundId]:Disconnect()
		else
			sound.Volume = volume2
		end
	end

	if connections[sound.SoundId] and connections[sound.SoundId].Connected then
		connections[sound.SoundId]:Disconnect()
	end

	connections[sound.SoundId] = RunService.Heartbeat:Connect(onHeartBeat)
end

function SoundManager:_createSoundEffect(className: string, name: string, properties, parent)
	local soundEffect = SoundEffects[className]

	if not soundEffect then
		error(className .. " does not exist in list of SoundEffects")
	end

	local instance = Instance.new(className)

	for k, property in pairs(properties) do
		instance[k] = property
	end

	instance.Parent = parent
	instance.Name = name
end

function SoundManager:PlaySound(key: string, options, p)
	local soundManager_Sounds = RobloxGui:FindFirstChild("SoundManager_Sounds")
	if not soundManager_Sounds then
		error("SoundManager's Sounds folder is missing. SoundManager has not been initialized.")
	end

	local sound = Sounds[key]
	if not sound then
		error(key .. " does not exist in library of Sounds")
		return
	end

	local joined = Cryo.Dictionary.join(v, sound.DefaultPlaybackProperties or {}, options or {})

	local sound2 = soundManager_Sounds:FindFirstChild(sound.Name)
	if not sound2 then
		sound2 = Instance.new("Sound")
		sound2.Parent = soundManager_Sounds
		sound2.SoundId = sound.SoundId
		sound2.Name = sound.Name
	end

	for _, child in pairs(sound2:GetChildren()) do
		child:Destroy()
	end

	if p then
		local soundManager_SoundGroups = RobloxGui:FindFirstChild("SoundManager_SoundGroups")
		local soundManager_SoundGroup = soundManager_SoundGroups:FindFirstChild(p.Name)
		sound2.SoundGroup = soundManager_SoundGroup
	end

	for k, v2 in pairs(joined) do
		if k ~= "FadeInTime" and k ~= "FadeOutTime" and k ~= "Effects" then
			sound2[k] = v2
		end
	end

	for _, soundEffect in ipairs(joined.SoundEffects or {}) do
		self:_createSoundEffect(soundEffect.Type, soundEffect.Name, soundEffect.Properties, sound2)
	end

	if joined.FadeInTime then
		sound2.Volume = 0

		fadeVolume(sound2, joined.FadeInTime, joined.Volume, key)
	end

	sound2:Play()
end

function SoundManager:StopSound(key: string)
	local soundManager_Sounds = RobloxGui:FindFirstChild("SoundManager_Sounds")
	if not soundManager_Sounds then
		error("SoundManager's Sounds folder is missing. SoundManager has not been initialized.")
	end

	local sound = Sounds[key]
	if not sound then
		error(key .. " does not exist in list of Sounds")
		return
	end

	local soundManager_Sound = soundManager_Sounds:FindFirstChild(sound.Name)
	if not soundManager_Sound then
		error(key .. " does not exist")
		return
	end

	local defaultPlaybackProperties = sound.DefaultPlaybackProperties
	local fadeOutTime = if defaultPlaybackProperties then defaultPlaybackProperties.FadeOutTime else nil

	if fadeOutTime then
		fadeVolume(soundManager_Sound, fadeOutTime, 0, key)
	else
		soundManager_Sound:Stop()
	end
end

function SoundManager:CreateSoundGroup(childName: string)
	local soundGroup = SoundGroups[childName]
	if not soundGroup then
		error("SoundGroup does not exist in list of SoundGroups")
		return
	end

	local soundManager_SoundGroups = RobloxGui:FindFirstChild("SoundManager_SoundGroups")
	if not soundManager_SoundGroups then
		error("SoundManager's SoundGroups folder is missing. SoundManager has not been initialized.")
		return
	end

	if soundManager_SoundGroups:FindFirstChild(childName) then
		warn("SoundGroup already exists")
		return
	end

	local soundGroup2 = Instance.new("SoundGroup")
	soundGroup2.Name = soundGroup.Name
	soundGroup2.Parent = soundManager_SoundGroups
	soundGroup2.Volume = soundGroup.Volume

	for _, soundEffect in ipairs(soundGroup.SoundEffects) do
		self:_createSoundEffect(soundEffect.Type, soundEffect.Name, soundEffect.Properties, soundGroup2)
	end
end

function SoundManager:SoundGroupAddSoundEffect(childName: string, data)
	local soundGroup = SoundGroups[childName]
	if not soundGroup then
		error("SoundGroup does not exist in list of SoundGroups")
		return
	end

	local soundManager_SoundGroups = RobloxGui:FindFirstChild("SoundManager_SoundGroups")
	if not soundManager_SoundGroups then
		error("SoundManager's SoundGroups folder is missing. SoundManager has not been initialized.")
		return
	end

	local soundManager_SoundGroup = soundManager_SoundGroups:FindFirstChild(childName)
	if not soundManager_SoundGroup then
		error("SoundGroup Instance not created")
		return
	end

	if soundManager_SoundGroup:FindFirstChild(data.Name) then
		error("SoundEffect with name " .. data.Name .. " already exists for sound group " .. childName)
		return
	end

	self:_createSoundEffect(data.Type, data.Name, data.Properties, soundManager_SoundGroup)
end

function SoundManager:SoundGroupRemoveSoundEffect(childName: string, childName2: string)
	local soundGroup = SoundGroups[childName]
	if not soundGroup then
		error("SoundGroup does not exist in list of SoundGroups")
		return
	end

	local soundManager_SoundGroups = RobloxGui:FindFirstChild("SoundManager_SoundGroups")
	if not soundManager_SoundGroups then
		error("SoundManager's SoundGroups folder is missing. SoundManager has not been initialized.")
		return
	end

	local soundManager_SoundGroup = soundManager_SoundGroups:FindFirstChild(childName)
	if not soundManager_SoundGroup then
		error("SoundGroup Instance not created")
		return
	end

	local child = soundManager_SoundGroup:FindFirstChild(childName2)
	if not child then
		error(childName2 .. " not found in " .. soundGroup.Name)
	end

	child:Destroy()
end

function SoundManager.init()
	local self = setmetatable({}, SoundManager)

	if RobloxGui:FindFirstChild("SoundManager_Sounds") then
		logger:warning("SoundManager already initialized")
	else
		local soundManagerSounds = Instance.new("Folder")
		soundManagerSounds.Name = "SoundManager_Sounds"
		soundManagerSounds.Parent = RobloxGui

		local soundManagerSoundGroups = Instance.new("Folder")
		soundManagerSoundGroups.Name = "SoundManager_SoundGroups"
		soundManagerSoundGroups.Parent = RobloxGui
	end

	return self
end

return SoundManager