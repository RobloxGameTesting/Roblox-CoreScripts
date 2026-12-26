local UserGameSettings = UserSettings():GetService("UserGameSettings")
local partyVoiceVolume = game:GetEngineFeature("PartyVoiceVolume")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrossExperience = script:FindFirstAncestor("CrossExperience")
local Types = require(CrossExperience.Types)

local defineFastInt = game:DefineFastInt("PartyVoiceAudioFaderVolumePerc", 100)
local audioPlayerUpdateAssetAPI = game:GetEngineFeature("AudioPlayerUpdateAssetAPI")

local PartyAudioPlayer = {}
PartyAudioPlayer.__index = PartyAudioPlayer

function PartyAudioPlayer.new()
	local self = {
		audioPlayers = {},
		isInitialized = false,
		sfxAudioFader = nil,
		onPartyVoiceVolumeChangedSignal = nil,
	}
	setmetatable(self, PartyAudioPlayer)
	return self
end

function PartyAudioPlayer:addSound(key, p: string)
	local audioPlayer = Instance.new("AudioPlayer")
	audioPlayer.Parent = workspace
	if audioPlayerUpdateAssetAPI then
		audioPlayer.Asset = p
	else
		audioPlayer.AssetId = p
	end

	local wire = Instance.new("Wire")
	wire.Parent = workspace

	wire.SourceInstance = audioPlayer
	wire.TargetInstance = self.sfxAudioFader

	self.audioPlayers[key] = audioPlayer
end

function PartyAudioPlayer:initialize()
	if defineFastInt ~= 100 then
		local audioFader = ReplicatedStorage:WaitForChild("AudioFader")
		audioFader.Volume = defineFastInt / 100
	end

	local audioDeviceOutput = Instance.new("AudioDeviceOutput")
	audioDeviceOutput.Parent = workspace

	local audioFader = Instance.new("AudioFader")
	audioFader.Parent = workspace
	if defineFastInt ~= 100 then
		audioFader.Volume = defineFastInt / 100
	end

	local wire = Instance.new("Wire")
	wire.Parent = workspace
	wire.SourceInstance = audioFader
	wire.TargetInstance = audioDeviceOutput

	self.sfxAudioFader = audioFader

	self:addSound("join", "rbxassetid://87296803139875")
	self:addSound("leave", "rbxassetid://108128059974752")

	self.isInitialized = true

	if partyVoiceVolume then
		self.onPartyVoiceVolumeChangedSignal = UserGameSettings:GetPropertyChangedSignal("PartyVoiceVolume")
			:Connect(function()
				self:playSound("join")
			end)
	end
end

function PartyAudioPlayer:playSound(key)
	if not self.isInitialized then
		self:initialize()
	end

	if not self.isInitialized or not self.audioPlayers[key] then
		return
	end

	self.audioPlayers[key].TimePosition = 0
	self.audioPlayers[key]:Play()
end

function PartyAudioPlayer:disconnect()
	if self.onPartyVoiceVolumeChangedSignal then
		self.onPartyVoiceVolumeChangedSignal:Disconnect()
	end
end

PartyAudioPlayer.default = PartyAudioPlayer.new()

return PartyAudioPlayer