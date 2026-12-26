local parent = script.Parent
local parent2 = parent.Parent

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local VoiceChatService = game:GetService("VoiceChatService")
local CoreGui = game:GetService("CoreGui")
local FFlagUseAudioDeviceInputAddedSignal = require(parent2.SharedFlags).FFlagUseAudioDeviceInputAddedSignal

local Constants = require(script.Parent.Constants)
local Flags = script.Parent.Flags
local Promise = require(parent2.Promise)
local PermissionsProtocol = require(parent2.PermissionsProtocol).PermissionsProtocol

local GetFFlagJoinWithoutMicPermissions = require(parent2.SharedFlags).GetFFlagJoinWithoutMicPermissions
local GetFFlagLocalMutedNilFix = require(parent2.SharedFlags).GetFFlagLocalMutedNilFix
local GetFFlagDebugVoiceChatMicPermissionCliBypass = require(Flags.GetFFlagDebugVoiceChatMicPermissionCliBypass)
local FFlagExpChatDictation = require(parent2.SharedFlags).FFlagExpChatDictation
local fFlagUseAudioAnalyzer = require(Flags.GetFFlagUseAudioAnalyzerForLocalMetering2)()
local GetFFlagMicConsumerRegistry = require(Flags.GetFFlagMicConsumerRegistry)
local FFlagMicSyncVoiceDeviceAcrossRejoin = require(Flags.FFlagMicSyncVoiceDeviceAcrossRejoin)
local FFlagMicPermissionCheckOnConsumerUnmute = require(Flags.FFlagMicPermissionCheckOnConsumerUnmute)
local FFlagMicRegistryIgnoreDefaultVoiceDevice = require(Flags.FFlagMicRegistryIgnoreDefaultVoiceDevice)
local FFlagMicPrivacyToastWithVoiceChat = require(Flags.FFlagMicPrivacyToastWithVoiceChat)
local FFlagAgeCheckJoinIntentUnmutes = require(parent2.SharedFlags).FFlagAgeCheckJoinIntentUnmutes
local FFlagHideMicWhileJoinVoiceShown = require(parent2.SharedFlags).FFlagHideMicWhileJoinVoiceShown
local FFlagFindVoiceChatDeviceByTag = require(Flags.FFlagFindVoiceChatDeviceByTag)
local Utils = require(script.Parent.Utils)

local PERMISSION_STATE = Constants.PERMISSION_STATE
local MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY = Constants.MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY

local _ = {
	VoiceChat = "VoiceChat",
	STT = "STT",
	DeveloperAudioDevice = "DeveloperAudioDevice",
}

local MicInputManager = {}
MicInputManager.__index = MicInputManager

function MicInputManager.new(options)
	local self = setmetatable({}, MicInputManager)

	self.log = options.log
	self.callbacks = options.callbacks

	self.localMuted = nil
	self.isTalking = false
	self.permissionState = if GetFFlagJoinWithoutMicPermissions() then PERMISSION_STATE.IDLE else nil
	self.muteChanged = Instance.new("BindableEvent")
	self.talkingChanged = Instance.new("BindableEvent")

	self.permissionPromise = nil
	self.isPlayerWatchingAd = false
	self._connections = {}
	self.localMeteringTask = nil

	if GetFFlagMicConsumerRegistry() then
		self._consumers = {}
		self._consumerCount = 0
		self.hasConsumersChanged = Instance.new("BindableEvent")
		self._activeConsumerType = nil
		self._levelDetectionTask = nil
		self._hasShownPrivacyToast = false
		self._hasShownPermDeniedToast = false
		self._micIndicatorReady = false
		self._developerDeviceConnections = {}
		self._developerAudioInstancesFolder = nil
		self.levelChanged = Instance.new("BindableEvent")
		self._lastLevel = 0
		self._hasConsumerMicPermission = false
		self._isRequestingConsumerMicPermission = false
	end

	return self
end

local function isIgnoredAudioInput(instance): boolean -- 3 equivalent calls inferred from this helper
	return instance:IsDescendantOf(CoreGui)
end

local function isLocalDefaultVoiceDevice(instance): boolean -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	return localPlayer ~= nil
		and VoiceChatService.EnableDefaultVoice == true
		and localPlayer:FindFirstChildOfClass("AudioDeviceInput") == instance
end

function MicInputManager:SetMicActive(active: boolean, context: string?)
	if self.localMuted == nil then
		self.log:trace("SetMicActive context: {} - Voice not connected yet", context)
		return
	end

	if self.localMuted == not active then
		return
	end

	self.log:trace("SetMicActive active: {} context: {}", active, context)

	if GetFFlagJoinWithoutMicPermissions() then
		if self.permissionState == PERMISSION_STATE.PENDING_MIC then
			self.log:debug("In pending mic mode, requesting permission")
			local function fn(p)
				if p.hasMicPermissions then
					self.permissionState = PERMISSION_STATE.LISTEN_AND_TALK
				else
					self.permissionState = PERMISSION_STATE.LISTEN_ONLY
				end
				self.log:debug("Got permissions, setting state to {}", self.permissionState)
				self:SetMicActive(active, context)
			end
			self.callbacks.emitGetPermissions(fn, { PermissionsProtocol.Permissions.MICROPHONE_ACCESS }, false)
			return
		elseif self.permissionState == PERMISSION_STATE.LISTEN_ONLY then
			self.log:debug("User tried to unmute despite being in listen only mode")
			self.callbacks.emitOnPermissionRequested()
			return
		end
	end

	if self.isPlayerWatchingAd then
		self.log:trace("User is watching an ad, skipping mic state change")
		return
	end

	if VoiceChatService.UseNewAudioApi then
		self.localMuted = not active
		self.log:trace("Setting self mute to {} context: {}", active, context)
		local sendMuteEvent = self.callbacks.getSendMuteEvent()
		if sendMuteEvent then
			sendMuteEvent:FireServer(active)
			local active2 = active and (not GetFFlagMicConsumerRegistry() or self._micIndicatorReady)
			for k in self.callbacks.getAudioDevices() do
				if k.Player and k.Player == Players.LocalPlayer then
					k.Active = active2
				end
			end
			if GetFFlagMicConsumerRegistry() then
				for _, consumer in self._consumers do
					if consumer.device and consumer.consumerType ~= "VoiceChat" then
						consumer.device.Active = active2
					end
				end
			end
			self.muteChanged:Fire(self.localMuted)
		else
			self.log:error("Could not find SendMuteEvent")
		end
	else
		local service = self.callbacks.getService()
		self.log:trace("Setting self mute to {} context: {}", not active, context)

		service:PublishPause(not active)
		self.localMuted = not active
		self.muteChanged:Fire(self.localMuted)
	end

	if self.localMuted then
		if GetFFlagMicConsumerRegistry() and self._lastLevel ~= 0 then
			self._lastLevel = 0
			self.levelChanged:Fire(0)
		end
	else
		self.talkingChanged:Fire(self.isTalking)
		self.callbacks.emitOnShowDataConsentToast()
		if FFlagMicPrivacyToastWithVoiceChat and GetFFlagMicConsumerRegistry() then
			self:_showPrivacyToastIfNonVoiceMicLive()
		end
	end

	if context then
		self.callbacks.reportVoiceMuteSelf(self.callbacks.getJoinWithVoiceMuteData({
			context = context,
			muted = self.localMuted,
		}))
	end

	self:_assertDeviceStateConsistency()
end

function MicInputManager:SetLocalMuted(localMuted: boolean?)
	self.localMuted = localMuted
end

function MicInputManager:SyncLocalAudioDeviceActive()
	if not VoiceChatService.UseNewAudioApi then
		return
	end
	if FFlagMicSyncVoiceDeviceAcrossRejoin then
		if self:_setLocalPlayerAudioDevicesActive(self:_shouldLocalAudioDeviceBeActive()) then
			self:_syncLocalAudioDeviceActiveToServer()
		end
		self:_assertDeviceStateConsistency()
		return
	end
	local active = self.localMuted == false and (not GetFFlagMicConsumerRegistry() or self._micIndicatorReady)
	for k in self.callbacks.getAudioDevices() do
		if k.Player and k.Player == Players.LocalPlayer then
			k.Active = active
		end
	end
	self:_assertDeviceStateConsistency()
end

function MicInputManager:_syncLocalAudioDeviceActiveToServer()
	task.spawn(function()
		local sendMuteEvent = self.callbacks.getSendMuteEvent()
		if not sendMuteEvent then
			return
		end
		local active = self:_shouldLocalAudioDeviceBeActive()
		if self:_setLocalPlayerAudioDevicesActive(active) then
			sendMuteEvent:FireServer(active)
		end
	end)
end

function MicInputManager:_shouldLocalAudioDeviceBeActive()
	return self.localMuted == false and (not GetFFlagMicConsumerRegistry() or self._micIndicatorReady)
end

function MicInputManager:_setLocalPlayerAudioDevicesActive(active: boolean)
	local flag = false
	for k in self.callbacks.getAudioDevices() do
		if k.Player and k.Player == Players.LocalPlayer then
			k.Active = active
			flag = true
		end
	end
	return flag
end

function MicInputManager:SetupEarlyAudioDeviceGuard()
	local function shouldDeactivate(instance) -- 3 equivalent calls inferred from this helper
		return VoiceChatService.UseNewAudioApi
			and not (FFlagExpChatDictation and isIgnoredAudioInput(instance)) -- inferred equivalent call
			and instance.Player == Players.LocalPlayer
			and instance.Active
			and self.localMuted == nil
	end

	local function guardDevice(instance)
		if shouldDeactivate(instance) then -- inferred equivalent call
			instance.Active = false
		end

		local playerChangedConnection = instance:GetPropertyChangedSignal("Player"):Connect(function()
			if shouldDeactivate(instance) then -- inferred equivalent call
				instance.Active = false
			end
		end)
		table.insert(self._connections, playerChangedConnection)

		local activeChangedConnection = instance:GetPropertyChangedSignal("Active"):Connect(function()
			if shouldDeactivate(instance) then -- inferred equivalent call
				instance.Active = false
			end
		end)
		table.insert(self._connections, activeChangedConnection)
	end

	local addedConnection = if FFlagUseAudioDeviceInputAddedSignal
		then SoundService.AudioDeviceInputAdded:Connect(function(instance)
			guardDevice(instance)
		end)
		else SoundService.AudioInstanceAdded:Connect(function(audioDeviceInput)
			if audioDeviceInput:IsA("AudioDeviceInput") then
				guardDevice(audioDeviceInput)
			end
		end)

	table.insert(self._connections, addedConnection)

	for _, audioDeviceInput in game:GetDescendants() do
		if audioDeviceInput:IsA("AudioDeviceInput") then
			guardDevice(audioDeviceInput)
		end
	end
end

function MicInputManager:SetAndSyncActive(state, active: boolean)
	if
		FFlagHideMicWhileJoinVoiceShown
		and active
		and GetFFlagMicConsumerRegistry()
		and not self._micIndicatorReady
		and state.Player == Players.LocalPlayer
	then
		active = false
	end
	state.Active = active
	local sendMuteEvent = self.callbacks.getSendMuteEvent()
	if sendMuteEvent and state.Player == Players.LocalPlayer then
		sendMuteEvent:FireServer(active)
	end
end

function MicInputManager:RequestMicPermission()
	if GetFFlagDebugVoiceChatMicPermissionCliBypass() then
		self.permissionState = PERMISSION_STATE.LISTEN_AND_TALK
		return Promise.resolve()
	end
	if self.permissionPromise then
		self.log:trace("PermissionProtocol already invoked")
		return self.permissionPromise
	end
	local list = { PermissionsProtocol.Permissions.MICROPHONE_ACCESS }

	local permissions = self.callbacks.requestPermissions(list)

	self.permissionPromise = permissions:andThen(function(p)
		self.callbacks.recordExperienceJoinMicPerm(p)
		if not p and not p.status then
			self.log:debug("No permission response, rejecting access")
			self.callbacks.reportJoinFailed("noPermissionResponse", nil)
			if self.callbacks.getPassInitErrorInPromiseReject() then
				return Promise.reject({ code = "INIT_ERROR_NO_PERM_RESPONSE" })
			end
			return Promise.reject()
		end
		self.log:debug("Permission status {}", p.status)

		local flag = p.status == PermissionsProtocol.Status.AUTHORIZED
		if self.callbacks.getPassInitErrorInPromiseReject() and not flag then
			return Promise.reject({ code = "INIT_ERROR_PERM_NOT_GRANTED" })
		end
		return flag and Promise.resolve() or Promise.reject()
	end)
		:andThen(function()
			self.callbacks.emitOnRequestMicPermissionResolved()
			return Promise.resolve()
		end)
		:catch(function()
			self.callbacks.emitOnRequestMicPermissionRejected()
			if self.callbacks.getPassInitErrorInPromiseReject() then
				return Promise.reject({ code = "INIT_ERROR_MIC_PERM_REJECTED" })
			end
			return Promise.reject()
		end)
	return self.permissionPromise
end

function MicInputManager:UpdateLocalMetering()
	self.isTalking = self.callbacks.isSignalActive(Players.LocalPlayer.UserId)
	if self.localMuted == false then
		self.talkingChanged:Fire(self.isTalking)
	end
end

function MicInputManager:SetupMicActivityListener(object)
	if fFlagUseAudioAnalyzer and VoiceChatService.UseNewAudioApi then
		if not self.localMeteringTask then
			self.localMeteringTask = task.spawn(function()
				while true do
					self:UpdateLocalMetering()
					task.wait()
				end
			end)
		end
	elseif object:GetVoiceChatApiVersion() >= MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY then
		local playerMicActivitySignalChangeConnection = object.PlayerMicActivitySignalChange:Connect(function(p)
			self.callbacks.onVoiceCapturedDuringVideoCapture(p.isActive)
			self.isTalking = p.isActive
			if GetFFlagLocalMutedNilFix() then
				if self.localMuted == false then
					self.talkingChanged:Fire(self.isTalking)
				end
			elseif not self.localMuted then
				self.talkingChanged:Fire(self.isTalking)
			end
		end)
		table.insert(self._connections, playerMicActivitySignalChangeConnection)
	end
end

function MicInputManager:SetAdMuteBlocked(isPlayerWatchingAd: boolean)
	self.isPlayerWatchingAd = isPlayerWatchingAd
end

function MicInputManager:RegisterConsumer(consumer): boolean
	if not GetFFlagMicConsumerRegistry() then
		return false
	end

	if self._consumers[consumer.id] then
		self.log:trace("Consumer already registered: {}", consumer.id)
		return true
	end

	local isVoiceChat = consumer.consumerType == "VoiceChat"
	if self.permissionState == PERMISSION_STATE.LISTEN_ONLY and isVoiceChat then
		self.log:debug("RegisterConsumer rejected for {}: voice chat permission denied", consumer.id)
		if not self._hasShownPermDeniedToast and self.callbacks.emitOnMicPermissionDeniedToast then
			self._hasShownPermDeniedToast = true
			self.callbacks.emitOnMicPermissionDeniedToast()
		end
		return false
	end

	local hasConsumer = false
	if isVoiceChat and consumer.device then
		local text = "dev_" .. tostring(consumer.device:GetDebugId())
		hasConsumer = self._consumers[text] ~= nil
		if hasConsumer then
			self:UnregisterConsumer(text, true)
		end
	end

	self._consumers[consumer.id] = consumer
	local consumerCount = self._consumerCount
	self._consumerCount += 1

	self:_updateActiveConsumerType()

	if consumerCount == 0 and not hasConsumer then
		self._micIndicatorReady = false
	end
	self.hasConsumersChanged:Fire(self._consumerCount)

	if consumer.device then
		local micIndicatorReady = self.localMuted == false and self._micIndicatorReady
		if consumer.device.Active ~= micIndicatorReady then
			consumer.device.Active = micIndicatorReady
		end
	end

	if FFlagMicPrivacyToastWithVoiceChat then
		self:_showPrivacyToastIfNonVoiceMicLive()
	end

	self.log:trace("Consumer registered: {} type={} count={}", consumer.id, consumer.consumerType, self._consumerCount)
	self:_assertDeviceStateConsistency()
	return true
end

function MicInputManager:UnregisterConsumer(text: string, flag: boolean?)
	if not GetFFlagMicConsumerRegistry() then
		return
	end

	local consumer = self._consumers[text]
	if not consumer then
		return
	end

	if consumer.wire then
		consumer.wire:Destroy()
	end
	if consumer.analyzer then
		consumer.analyzer:Destroy()
	end

	if consumer.device and consumer.device.Active then
		consumer.device.Active = false
	end

	self._consumers[text] = nil
	self._consumerCount -= 1

	self:_updateActiveConsumerType()

	if self._consumerCount == 0 and not flag then
		self.localMuted = nil
		self._micIndicatorReady = false
		self:_stopLevelDetectionTask()

		if FFlagHideMicWhileJoinVoiceShown then
			self:_setLocalPlayerAudioDevicesActive(false)
		end
	end
	if not flag then
		self.hasConsumersChanged:Fire(self._consumerCount)
	end

	self.log:trace("Consumer unregistered: {} count={}", text, self._consumerCount)
end

function MicInputManager:_showPrivacyToastIfNonVoiceMicLive()
	if self._hasShownPrivacyToast or not self.callbacks.emitOnMicFirstUnmutePrivacy then
		return
	end
	if self.localMuted ~= false or not self._micIndicatorReady then
		return
	end
	for _, consumer in self._consumers do
		if consumer.consumerType ~= "VoiceChat" then
			self._hasShownPrivacyToast = true
			self.callbacks.emitOnMicFirstUnmutePrivacy()
			return
		end
	end
end

function MicInputManager:SetMicIndicatorReady(micIndicatorReady: boolean)
	if not GetFFlagMicConsumerRegistry() then
		return
	end
	if self._micIndicatorReady == micIndicatorReady then
		if FFlagHideMicWhileJoinVoiceShown and not micIndicatorReady then
			self:_setLocalPlayerAudioDevicesActive(false)
		end
		return
	end

	self._micIndicatorReady = micIndicatorReady
	local active = micIndicatorReady and self.localMuted == false
	for _, consumer in self._consumers do
		if consumer.device and consumer.device.Active ~= active then
			consumer.device.Active = active
		end
	end

	if FFlagMicPrivacyToastWithVoiceChat and active then
		self:_showPrivacyToastIfNonVoiceMicLive()
	end

	if FFlagHideMicWhileJoinVoiceShown and not micIndicatorReady then
		self:_setLocalPlayerAudioDevicesActive(false)
	end

	if
		FFlagMicSyncVoiceDeviceAcrossRejoin
		and VoiceChatService.UseNewAudioApi
		and self._activeConsumerType == "VoiceChat"
	then
		self:_syncLocalAudioDeviceActiveToServer()
	end

	self:_assertDeviceStateConsistency()
end

function MicInputManager:GetConsumerCount()
	if not GetFFlagMicConsumerRegistry() then
		return 0
	end
	return self._consumerCount
end

function MicInputManager:HasConsumer(key: string): boolean
	if not GetFFlagMicConsumerRegistry() then
		return false
	end
	return self._consumers[key] ~= nil
end

function MicInputManager:GetActiveConsumerType()
	if not GetFFlagMicConsumerRegistry() then
		return nil
	end
	return self._activeConsumerType
end

function MicInputManager:_updateActiveConsumerType()
	self._activeConsumerType = nil
	for _, consumer in self._consumers do
		if consumer.consumerType == "VoiceChat" then
			self._activeConsumerType = "VoiceChat"
			self:_stopLevelDetectionTask()
			return
		end
		if self._activeConsumerType == nil then
			self._activeConsumerType = consumer.consumerType
		end
	end

	if self._activeConsumerType and self._activeConsumerType ~= "VoiceChat" then
		self:_startLevelDetectionTask()
	end
end

function MicInputManager:_startLevelDetectionTask()
	if self._levelDetectionTask then
		return
	end
	self._levelDetectionTask = task.spawn(function()
		while true do
			self:_updateCustomLevelDetection()
			task.wait()
		end
	end)
end

function MicInputManager:_stopLevelDetectionTask()
	if self._levelDetectionTask then
		task.cancel(self._levelDetectionTask)
		self._levelDetectionTask = nil
	end
end

function MicInputManager:_updateCustomLevelDetection()
	if self.localMuted ~= false then
		return
	end

	local maxClamped = 0
	for _, consumer in self._consumers do
		if not consumer.analyzer then
			continue
		end
		local peakLevel = consumer.analyzer.PeakLevel
		if peakLevel > 0 then
			local v = math.log10(peakLevel) * 20
			if v > -36 then
				local clamped = math.clamp((v - -36) / 36, 0, 1)
				if clamped > maxClamped then
					maxClamped = clamped
				end
			end
		end
	end

	local lastLevel = math.floor(maxClamped * 100 / 20 + 0.5) * 20
	lastLevel = math.clamp(lastLevel, 0, 100)

	self.isTalking = lastLevel > 0
	self.talkingChanged:Fire(self.isTalking)

	if GetFFlagMicConsumerRegistry() and lastLevel ~= self._lastLevel then
		self._lastLevel = lastLevel
		self.levelChanged:Fire(lastLevel)
	end
end

function MicInputManager:_isVoiceChatDevice(device): boolean
	for _, consumer in self._consumers do
		if consumer.consumerType == "VoiceChat" then
			if consumer.device == device then
				return true
			end

			if
				(
					not FFlagFindVoiceChatDeviceByTag
					or not Utils.canFindVoiceChatAudioDeviceInputByTag(VoiceChatService)
					or Utils.isVoiceChatAudioDeviceInput(device)
				)
				and consumer.device == nil
				and device.Player == Players.LocalPlayer
			then
				consumer.device = device
				device.Active = self.localMuted == false and self._micIndicatorReady
				return true
			end
		end
	end
	return false
end

function MicInputManager:_isDeveloperDevice(instance): boolean
	if isIgnoredAudioInput(instance) then -- inferred equivalent call
		return false
	end

	if self:_isVoiceChatDevice(instance) then
		return false
	end

	if FFlagMicRegistryIgnoreDefaultVoiceDevice then
		if FFlagFindVoiceChatDeviceByTag then
			if
				Utils.canFindVoiceChatAudioDeviceInputByTag(VoiceChatService)
				and Utils.isVoiceChatAudioDeviceInput(instance)
			then
				return false
			end
		elseif isLocalDefaultVoiceDevice(instance) then -- inferred equivalent call
			return false
		end
	end

	return instance.Player == Players.LocalPlayer
end

function MicInputManager:_getDeveloperAudioInstancesFolder()
	if self._developerAudioInstancesFolder then
		return self._developerAudioInstancesFolder
	end

	local micConsumerRegistry = Instance.new("Folder")
	micConsumerRegistry.Name = "MicConsumerRegistry"
	micConsumerRegistry.Parent = CoreGui
	self._developerAudioInstancesFolder = micConsumerRegistry
	return micConsumerRegistry
end

function MicInputManager:_registerDeveloperDevice(object)
	local id = "dev_" .. tostring(object:GetDebugId())

	if self._consumers[id] then
		return
	end

	local developerAudioInstancesFolder = self:_getDeveloperAudioInstancesFolder()
	local audioAnalyzer = Instance.new("AudioAnalyzer")
	audioAnalyzer.Parent = developerAudioInstancesFolder

	local wire = Instance.new("Wire")
	wire.SourceInstance = object
	wire.TargetInstance = audioAnalyzer
	wire.Parent = developerAudioInstancesFolder

	local consumer = self:RegisterConsumer({
		id = id,
		consumerType = "DeveloperAudioDevice",
		device = object,
		analyzer = audioAnalyzer,
		wire = wire,
	})

	if not consumer then
		wire:Destroy()
		audioAnalyzer:Destroy()
	end
end

function MicInputManager:_unregisterDeveloperDevice(object)
	self:UnregisterConsumer("dev_" .. tostring(object:GetDebugId()))
end

function MicInputManager:SetupDeveloperDeviceTracking()
	if not GetFFlagMicConsumerRegistry() then
		return
	end

	local function onDeviceAdded(instance)
		if self._developerDeviceConnections[instance] then
			return
		elseif isIgnoredAudioInput(instance) then -- inferred equivalent call
			return
		end

		if self:_isDeveloperDevice(instance) then
			self:_registerDeveloperDevice(instance)
		end

		local connections = {}

		local playerChangedConnection = instance:GetPropertyChangedSignal("Player"):Connect(function()
			if self:_isDeveloperDevice(instance) then
				self:_registerDeveloperDevice(instance)
			else
				self:_unregisterDeveloperDevice(instance)
			end
		end)
		table.insert(connections, playerChangedConnection)

		local ancestryChangedConnection = instance.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				self:_unregisterDeveloperDevice(instance)
				local developerDeviceConnection = self._developerDeviceConnections[instance]
				if developerDeviceConnection then
					for _, connection in developerDeviceConnection do
						connection:Disconnect()
					end
					self._developerDeviceConnections[instance] = nil
				end
			elseif FFlagMicRegistryIgnoreDefaultVoiceDevice then
				if self:_isDeveloperDevice(instance) then
					self:_registerDeveloperDevice(instance)
				else
					self:_unregisterDeveloperDevice(instance)
				end
			end
		end)
		table.insert(connections, ancestryChangedConnection)

		self._developerDeviceConnections[instance] = connections
	end

	local addedConnection = if FFlagUseAudioDeviceInputAddedSignal
		then SoundService.AudioDeviceInputAdded:Connect(function(instance)
			onDeviceAdded(instance)
		end)
		else SoundService.AudioInstanceAdded:Connect(function(audioDeviceInput)
			if audioDeviceInput:IsA("AudioDeviceInput") then
				onDeviceAdded(audioDeviceInput)
			end
		end)

	table.insert(self._connections, addedConnection)

	for _, audioDeviceInput in game:GetDescendants() do
		if audioDeviceInput:IsA("AudioDeviceInput") then
			onDeviceAdded(audioDeviceInput)
		end
	end
end

function MicInputManager:SetMicActiveForAllConsumers(flag: boolean, p: string?)
	if not GetFFlagMicConsumerRegistry() then
		return
	end

	if flag then
		if self.isPlayerWatchingAd then
			self.log:trace("SetMicActiveForAllConsumers: blocked by ad-mute")
			return
		end

		if FFlagMicPermissionCheckOnConsumerUnmute and not self._hasConsumerMicPermission then
			self:_requestConsumerMicPermission(p)
			return
		end

		if not FFlagMicPermissionCheckOnConsumerUnmute and GetFFlagJoinWithoutMicPermissions() then
			if self.permissionState == PERMISSION_STATE.LISTEN_ONLY then
				self.log:debug("SetMicActiveForAllConsumers: permission denied")
				if not self._hasShownPermDeniedToast and self.callbacks.emitOnMicPermissionDeniedToast then
					self._hasShownPermDeniedToast = true
					self.callbacks.emitOnMicPermissionDeniedToast()
				end
				return
			elseif self.permissionState == PERMISSION_STATE.PENDING_MIC then
				self.log:debug("SetMicActiveForAllConsumers: requesting permission")
				local function fn(p2)
					if p2.hasMicPermissions then
						self.permissionState = PERMISSION_STATE.LISTEN_AND_TALK
					else
						self.permissionState = PERMISSION_STATE.LISTEN_ONLY
					end
					self:SetMicActiveForAllConsumers(flag, p)
				end
				self.callbacks.emitGetPermissions(
					fn,
					{ PermissionsProtocol.Permissions.MICROPHONE_ACCESS },
					false
				)
				return
			end
		end
	end

	local micIndicatorReady = flag and self._micIndicatorReady
	for _, consumer in self._consumers do
		if consumer.device then
			consumer.device.Active = micIndicatorReady
		end
	end

	self.localMuted = not flag
	self.muteChanged:Fire(self.localMuted)

	if flag and not self._hasShownPrivacyToast then
		local found = false
		for _, consumer in self._consumers do
			if consumer.consumerType == "VoiceChat" then
				found = true
				break
			end
		end

		local flag2 = not FFlagAgeCheckJoinIntentUnmutes or self._consumerCount > 0
		if not found and flag2 and self.callbacks.emitOnMicFirstUnmutePrivacy then
			self._hasShownPrivacyToast = true
			self.callbacks.emitOnMicFirstUnmutePrivacy()
		end
	end

	if flag then
		self.talkingChanged:Fire(self.isTalking)
		self.callbacks.emitOnShowDataConsentToast()
	elseif self._lastLevel ~= 0 then
		self._lastLevel = 0
		self.levelChanged:Fire(0)
	end

	self:_assertDeviceStateConsistency()
end

function MicInputManager:_requestConsumerMicPermission(p: string?)
	if self._isRequestingConsumerMicPermission then
		return
	end
	self._isRequestingConsumerMicPermission = true

	local function onResult(p2: string?)
		self._isRequestingConsumerMicPermission = false
		self.log:debug("Consumer mic permission status {}", p2)

		local flag = p2 == PermissionsProtocol.Status.AUTHORIZED or p2 == PermissionsProtocol.Status.UNSUPPORTED
		if not flag then
			if self.callbacks.emitOnMicPermissionDeniedToast then
				self.callbacks.emitOnMicPermissionDeniedToast()
			end
			return
		end

		self._hasConsumerMicPermission = true

		if self._activeConsumerType ~= nil and self._activeConsumerType ~= "VoiceChat" then
			self:SetMicActiveForAllConsumers(true, p)
		end
	end

	if GetFFlagDebugVoiceChatMicPermissionCliBypass() then
		onResult(PermissionsProtocol.Status.AUTHORIZED)
		return
	end

	self.callbacks.requestPermissions({ PermissionsProtocol.Permissions.MICROPHONE_ACCESS }):andThen(function(p)
		onResult(if p then p.status else nil)
	end, function(err)
		self.log:warning("Consumer mic permission request failed: {}", tostring(err))
		onResult(nil)
	end)
end

function MicInputManager:Disconnect()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	self._connections = {}
	if self.localMeteringTask then
		task.cancel(self.localMeteringTask)
		self.localMeteringTask = nil
	end

	if GetFFlagMicConsumerRegistry() then
		self:_stopLevelDetectionTask()
		for _, developerDeviceConnection in self._developerDeviceConnections do
			for _, connection in developerDeviceConnection do
				connection:Disconnect()
			end
		end
		self._developerDeviceConnections = {}
		for _, consumer in self._consumers do
			if consumer.wire then
				consumer.wire:Destroy()
			end
			if consumer.analyzer then
				consumer.analyzer:Destroy()
			end
		end
		self._consumers = {}
		self._consumerCount = 0
		if self._developerAudioInstancesFolder then
			self._developerAudioInstancesFolder:Destroy()
			self._developerAudioInstancesFolder = nil
		end
	end
end

function MicInputManager:_assertDeviceStateConsistency()
	local active = self.localMuted == false and (not GetFFlagMicConsumerRegistry() or self._micIndicatorReady)
	for k in self.callbacks.getAudioDevices() do
		if k.Player and k.Player == Players.LocalPlayer and k.Active ~= active then
			self.log:warning(
				"MicManager consistency: device.Active={} expected={} localMuted={}",
				k.Active,
				active,
				self.localMuted
			)
		end
	end

	if GetFFlagMicConsumerRegistry() then
		for _, consumer in self._consumers do
			if consumer.device and consumer.device.Active ~= active then
				self.log:warning(
					"MicManager consistency (consumer {}): device.Active={} expected={} localMuted={}",
					consumer.id,
					consumer.device.Active,
					active,
					self.localMuted
				)
			end
		end

		if self._consumerCount == 0 and self.localMuted ~= nil then
			self.log:warning("MicManager consistency: no consumers but localMuted={}", self.localMuted)
		end
	end
end

return MicInputManager