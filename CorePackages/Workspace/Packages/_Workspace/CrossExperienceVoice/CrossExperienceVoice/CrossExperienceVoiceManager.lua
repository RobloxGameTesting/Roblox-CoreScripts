local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local ExperienceService = game:GetService("ExperienceService")
local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")
local NotificationService = game:GetService("NotificationService")
local Players = game:GetService("Players")
local dependencies = require(CrossExperienceVoice.dependencies)

local Promise = dependencies.Promise

local CrossExperience = dependencies.CrossExperience
local Communication = CrossExperience.Communication
local SharedFlags = dependencies.SharedFlags
local LuauPolyfill = dependencies.LuauPolyfill
local Constants = require(CrossExperienceVoice.Common.Constants)
local CrossExperienceVoiceAnalytics = require(CrossExperienceVoice.CrossExperienceVoiceAnalytics)
local Logger = require(CrossExperienceVoice.Logger)
local Flags = require(CrossExperienceVoice.Flags)

local createPersistenceMiddleware = CrossExperience.Middlewares.createPersistenceMiddleware

local CrossExperienceVoiceManager = {}
CrossExperienceVoiceManager.__index = CrossExperienceVoiceManager

local getFFlagJoinCrossExpVoiceWithPartyId = SharedFlags.getFFlagJoinCrossExpVoiceWithPartyId
local getFFlagEnableCrossExpVoiceMemoryCheck = SharedFlags.getFFlagEnableCrossExpVoiceMemoryCheck
local GetFFlagEnableCrossExperienceVoiceCaptureMute = SharedFlags.GetFFlagEnableCrossExperienceVoiceCaptureMute
local FStringTimeoutLoadingLocalPlayerInBackgroundDM = SharedFlags.FStringTimeoutLoadingLocalPlayerInBackgroundDM
local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")
local recordJoinAttemptIdForCEV = game:GetEngineFeature("RecordJoinAttemptIdForCEV")

local FIntPartyVoiceJoinRequestPulseCheckTimeout = SharedFlags.FIntPartyVoiceJoinRequestPulseCheckTimeout

local BACKGROUND_DM_STATUS = CrossExperience.Constants.BACKGROUND_DM_STATUS
local AUDIO_FOCUS_MANAGEMENT = CrossExperience.Constants.AUDIO_FOCUS_MANAGEMENT
local LOCAL_PLAYER_LOADING_TIMEOUT_ENUM = CrossExperience.Constants.LOCAL_PLAYER_LOADING_TIMEOUT_ENUM

local CEV_JOIN_ATTEMPT_ID_KEY = CrossExperience.Constants.CEV_JOIN_ATTEMPT_ID_KEY

local persistenceMiddleware = createPersistenceMiddleware({
	storeKey = CrossExperience.Constants.STORAGE_CEV_STORE_KEY,
})

local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local FFlagFixCrossExperienceVoiceExecutePrint = SharedFlags.FFlagFixCrossExperienceVoiceExecutePrint

local defineFastString = game:DefineFastString("CrossExpVoicePlaceId", tostring(Constants.DEFAULT_EXPERIENCE_PLACE_ID))

local function fn() end

local function fn2() -- 3 equivalent calls inferred from this helper
	if game.PlaceId == 0 then
		return CrossExperience.Constants.EXPERIENCE_TYPE_LUAAPP
	end
	return CrossExperience.Constants.EXPERIENCE_TYPE_UGC
end

function CrossExperienceVoiceManager.new()
	local self = {
		joinRequestPulseCheckId = nil,
		connections = {},
		isInitialized = false,
		isConnected = false,
		shouldIgnoreMemoryWarning = false,
		hasExperienceStarted = false,
		observersInitialized = false,
		currentCevJoinAttemptId = nil,
		ExperienceJoined = Instance.new("BindableEvent"),
		ExperienceJoinFailed = Instance.new("BindableEvent"),
		ExperienceLeft = Instance.new("BindableEvent"),
		JoinFeasibilityCheckPerformed = Instance.new("BindableEvent"),
		JoinRequestPulseCheck = Instance.new("BindableEvent"),
		JoinRequested = Instance.new("BindableEvent"),
		JoinRequestSubmitted = Instance.new("BindableEvent"),
		MemoryLow = Instance.new("BindableEvent"),
		VoiceEuModalConsented = Instance.new("BindableEvent"),
		VoiceEuModalRefused = Instance.new("BindableEvent"),
		cevEventManager = CrossExperience.EventManager.new(fn2(), false), -- inferred equivalent call
		voiceAnalytics = CrossExperienceVoiceAnalytics.default,
		isActiveDM = true,
	}

	setmetatable(self, CrossExperienceVoiceManager)
	return self
end

function CrossExperienceVoiceManager:logPartyVoiceTimeout()
	self.voiceAnalytics:logPartyVoiceTimeout(self.currentPartyId)
end

function CrossExperienceVoiceManager:initialize()
	self.voiceAnalytics:initialize(self.cevEventManager)

	if self.isInitialized == true then
		return
	end

	table.insert(
		self.connections,
		ExperienceService:RegisterForExperienceJoin(function()
			if fn2() == CrossExperience.Constants.EXPERIENCE_TYPE_LUAAPP then -- inferred equivalent call
				self.isActiveDM = false
			end
		end)
	)

	table.insert(
		self.connections,
		ExperienceService:RegisterForExperienceLeave(function()
			if fn2() == CrossExperience.Constants.EXPERIENCE_TYPE_LUAAPP then -- inferred equivalent call
				self.isActiveDM = true
			end
		end)
	)

	table.insert(
		self.connections,
		ExperienceService.OnCrossExperienceStarted:Connect(function(_, _)
			self.voiceAnalytics:logPartyVoiceOnCrossExperienceStartedSignalReceived(
				self.hasExperienceStarted,
				self.isActiveDM
			)

			if self.hasExperienceStarted then
				return
			end

			if self.observersInitialized then
				Logger:info("Observers already initialized, skipping duplicate setup")
				return
			end

			self.observersInitialized = true
			Logger:info("Initializing observers for the first time")

			self.cevEventManager:addObserver(CrossExperience.Constants.EVENTS.PARTY_VOICE_STATUS_CHANGED, function(p)
				self.voiceAnalytics:logPartyVoiceStateChangeHandlerRun(self.isActiveDM, p)
				if not self.isActiveDM then
					return
				end

				if
					Flags.FFlagFireErrorRCCTimeoutSignal
					and p.status == CrossExperience.Constants.VOICE_STATUS.ERROR_RCC_TIMEOUT
				then
					self.voiceAnalytics:logPartyVoiceTimeout(self.currentPartyId)
				elseif Flags.FFlagPartyVoiceLogActiveDM then
					local v
					if self.isActiveDM then
						v = CrossExperience.Constants.EXPERIENCE_TYPE_LUAAPP
					else
						v = CrossExperience.Constants.EXPERIENCE_TYPE_UGC
					end

					if p.status == CrossExperience.Constants.VOICE_STATUS.VOICE_CONNECTED then
						self.voiceAnalytics:logPartyVoiceConnectedState(p, self.currentPartyId, v)
					end

					self.voiceAnalytics:logPartyVoiceStatusChanged(p, self.currentPartyId, v)
				else
					if p.status == CrossExperience.Constants.VOICE_STATUS.VOICE_CONNECTED then
						self.voiceAnalytics:logPartyVoiceConnectedState(p, self.currentPartyId, "")
					end

					self.voiceAnalytics:logPartyVoiceStatusChanged(p, self.currentPartyId, "")
				end

				if
					FStringTimeoutLoadingLocalPlayerInBackgroundDM ~= LOCAL_PLAYER_LOADING_TIMEOUT_ENUM.Disable
					and p.status == CrossExperience.Constants.VOICE_STATUS.ERROR_BACKGROUND_DM_LOAD_LOCALPLAYER_TIMEOUT
					or p.status == CrossExperience.Constants.VOICE_STATUS.ERROR_VOICE_DISCONNECTED
					or Flags.FFlagFireErrorRCCTimeoutSignal
						and p.status == CrossExperience.Constants.VOICE_STATUS.ERROR_RCC_TIMEOUT
				then
					self:leave()
				end
			end)
			self.cevEventManager:addObserver(CrossExperience.Constants.EVENTS.PARTY_VOICE_GAME_JOIN_FAILED, function(p)
				self.ExperienceJoinFailed:Fire()
				local userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else 0
				local text = "PARTY_VOICE_GAME_JOIN_FAILED:-1"
				if p and p.state then
					text = "PARTY_VOICE_GAME_JOIN_FAILED:" .. tostring(p.state)
				end
				self.voiceAnalytics:logPartyVoiceJoinFailure(self.currentPartyId, text, userId)
			end)
			if getFFlagEnableCrossExpVoiceMemoryCheck() then
				self.cevEventManager:addObserver(CrossExperience.Constants.EVENTS.PARTY_VOICE_MEMORY_LOW, function()
					self:ignoreMemoryWarning()
					if not self.shouldIgnoreMemoryWarning then
						self.MemoryLow:Fire()
						self.shouldIgnoreMemoryWarning = true
					end
				end)
			end
			self.ExperienceJoined:Fire()
			self.hasExperienceStarted = true
		end)
	)

	table.insert(
		self.connections,
		ExperienceService.OnCrossExperienceStopped:Connect(function(_, _)
			self:disconnect()
			self.ExperienceLeft:Fire()
			self:resetCEVMemStorage()
		end)
	)

	table.insert(
		self.connections,
		NotificationService.RobloxEventReceived:Connect(function(p)
			if p.detailType == "SignOut" then
				self:onUserLogout()
			end
		end)
	)

	self.isInitialized = true
end

function CrossExperienceVoiceManager:onUserLogout()
	if self.hasExperienceStarted then
		self:leave()
	end
	if self.isConnected then
		self:disconnect()
		self.ExperienceLeft:Fire()
		self:resetCEVMemStorage()
	end
end

function CrossExperienceVoiceManager:getIsConnected()
	return self.isConnected
end

function CrossExperienceVoiceManager:setAsDisconnected()
	self.isConnected = false
	self.hasExperienceStarted = false
	if self.ExperienceLeft then
		self.ExperienceLeft:Fire()
	end
end

function CrossExperienceVoiceManager:setAsConnected()
	if not self.isInitialized then
		self:initialize()
	end
	self.isConnected = true
	self.hasExperienceStarted = true
	self.ExperienceJoined:Fire()
end

function CrossExperienceVoiceManager:getIsBackgroundDMActive()
	return Promise.new(function(resolve, reject)
		Communication.execute(
			CrossExperience.Constants.COMMUNICATIONS.EXECUTE_GET_BACKGROUND_DM_STATE,
			{},
			function(p)
				resolve(p.status == BACKGROUND_DM_STATUS.ACTIVE or p.status == BACKGROUND_DM_STATUS.BACKGROUND)
			end,
			function()
				reject()
			end
		)
	end)
end

function CrossExperienceVoiceManager:getPartyVoiceDebugStats()
	if not game:GetEngineFeature("VoiceChatDevConsoleTab2Enabled") then
		return Promise.resolve({})
	end

	return Promise.new(function(resolve, reject)
		Communication.execute(
			CrossExperience.Constants.COMMUNICATIONS.EXECUTE_GET_PARTY_VOICE_DEBUG_STATS,
			{},
			function(p)
				resolve(p)
			end,
			function()
				reject()
			end
		)
	end)
end

function CrossExperienceVoiceManager:performJoinFeasibilityCheck()
	if not getFFlagEnableCrossExpVoiceMemoryCheck() then
		return true
	end
	local success, result = pcall(function()
		return game:GetService("PerformanceControlService")
	end)

	if not success or not result then
		self.JoinFeasibilityCheckPerformed:Fire(false)
		return false
	end

	local success2, result2 = pcall(function()
		return result:IsCrossExperienceLaunchFeasible(
			CrossExperience.Constants.EXPERIENCE_TYPE_VOICE
		)
	end)

	if not success2 then
		if FFlagFixCrossExperienceVoiceExecutePrint then
			Logger:warning("performJoinFeasibilityCheck() - failed to check feasibility", result2)
		else
			Logger:warn("performJoinFeasibilityCheck() - failed to check feasibility", result2)
		end
		self.JoinFeasibilityCheckPerformed:Fire(false)
		return false
	end

	self.JoinFeasibilityCheckPerformed:Fire(result2)
	return result2
end

function CrossExperienceVoiceManager:ignoreMemoryWarning()
	if not getFFlagEnableCrossExpVoiceMemoryCheck() then
		return
	end

	Communication.execute(
		CrossExperience.Constants.COMMUNICATIONS.EXECUTE_PARTY_VOICE_IGNORE_LOW_MEMORY,
		{},
		fn,
		fn
	)
end

function CrossExperienceVoiceManager:join(data)
	if data.shouldIgnoreMemoryWarning then
		self.shouldIgnoreMemoryWarning = true
	end

	if not self.isInitialized then
		self:initialize()
	end

	local number = tonumber(defineFastString)

	if self.isConnected and not data.force then
		if FFlagFixCrossExperienceVoiceExecutePrint then
			Logger:info("CrossExperienceVoiceManager:join() - already connected, returning early.")
		else
			print("CrossExperienceVoiceManager:join() - already connected, returning early.")
		end
		self.JoinRequestSubmitted:Fire(true)
		return
	end

	if game:GetEngineFeature("CEVGetBackgroundState") then
		local success, result = self:getIsBackgroundDMActive():await()
		if success and result and not data.force then
			self:setAsConnected()
			self.JoinRequestSubmitted:Fire(true)
			return
		end
	end

	self.currentCevJoinAttemptId = HttpService:GenerateGUID(false)

	pcall(function()
		MemStorageService:SetItem(CEV_JOIN_ATTEMPT_ID_KEY, self.currentCevJoinAttemptId)
	end)

	self.voiceAnalytics:logPartyVoiceJoinAttempt({
		isConnected = self.isConnected,
		targetPlaceId = number,
		partyId = data.partyId,
		userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else 0,
		activeDm = if self.isActiveDM
			then CrossExperience.Constants.EXPERIENCE_TYPE_LUAAPP
			else CrossExperience.Constants.EXPERIENCE_TYPE_UGC,
	})

	self.JoinRequested:Fire()
	if FIntPartyVoiceJoinRequestPulseCheckTimeout > 0 then
		if self.joinRequestPulseCheckId then
			clearTimeout(self.joinRequestPulseCheckId)
			self.joinRequestPulseCheckId = nil
		end
		self.joinRequestPulseCheckId = setTimeout(function()
			self.JoinRequestPulseCheck:Fire()
		end, FIntPartyVoiceJoinRequestPulseCheckTimeout)
	end

	self.isConnected = true

	if getFFlagJoinCrossExpVoiceWithPartyId() then
		if not data or not data.partyId then
			if FFlagFixCrossExperienceVoiceExecutePrint then
				Logger:warning(
					"CrossExperienceVoiceManager:join() - params.partyId is required to join cross experience voice"
				)
			else
				Logger:warn(
					"CrossExperienceVoiceManager:join() - params.partyId is required to join cross experience voice"
				)
			end
			self.isConnected = false
			self.currentPartyId = nil
			self.JoinRequestSubmitted:Fire(self.isConnected)
			return
		end

		self.currentPartyId = data.partyId
		local success, result = pcall(function()
			Logger:info(
				"CrossExperienceVoiceManager:join() - starting cross experience voice with partyId " .. data.partyId
			)
			ExperienceService:StartCrossExperience(CrossExperience.Constants.EXPERIENCE_TYPE_VOICE, {
				partyId = data.partyId,
				placeId = number,
				joinAttemptId = if recordJoinAttemptIdForCEV then self.currentCevJoinAttemptId else nil,
			})
		end)

		if not success then
			if FFlagFixCrossExperienceVoiceExecutePrint then
				Logger:warning("Failed to join cross experience voice with partyId " .. data.partyId, result)
			else
				Logger:warn("Failed to join cross experience voice with partyId " .. data.partyId, result)
			end
			local userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else 0
			self.voiceAnalytics:logPartyVoiceJoinFailure(data.partyId, result, userId)
			self.currentPartyId = nil
		end
	else
		local success, result = pcall(function()
			Logger:info("CrossExperienceVoiceManager:join() - starting cross experience voice")
			ExperienceService:StartCrossExperience(CrossExperience.Constants.EXPERIENCE_TYPE_VOICE, {
				placeId = number,
				joinAttemptId = if recordJoinAttemptIdForCEV then self.currentCevJoinAttemptId else nil,
			})
		end)

		if not success then
			if FFlagFixCrossExperienceVoiceExecutePrint then
				Logger:warning("Failed to join cross experience voice: ", result)
			else
				Logger:warn("Failed to join cross experience voice: ", result)
			end
			self.isConnected = false
			self.currentPartyId = nil
		end
	end

	self.JoinRequestSubmitted:Fire(self.isConnected)
end

function CrossExperienceVoiceManager:changeInputDevice(deviceName: string, deviceGuid: string)
	Communication.execute(CrossExperience.Constants.COMMUNICATIONS.EXECUTE_CHANGE_PARTY_VOICE_INPUT_DEVICE, {
		deviceName = deviceName,
		deviceGuid = deviceGuid,
	}, fn, fn)
end

function CrossExperienceVoiceManager:changeOutputDevice(deviceName: string, deviceGuid: string)
	Communication.execute(CrossExperience.Constants.COMMUNICATIONS.EXECUTE_CHANGE_PARTY_VOICE_OUTPUT_DEVICE, {
		deviceName = deviceName,
		deviceGuid = deviceGuid,
	}, fn, fn)
end

function CrossExperienceVoiceManager:muteVoiceParticipant(userId: number)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.MUTE_PARTY_VOICE_PARTICIPANT, {
		userId = userId,
	})

	self.voiceAnalytics:logPartyVoiceMuteParticipant(self.currentPartyId, userId)
end

function CrossExperienceVoiceManager:unmuteVoiceParticipant(userId: number)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.UNMUTE_PARTY_VOICE_PARTICIPANT, {
		userId = userId,
	})

	self.voiceAnalytics:logPartyVoiceUnmuteParticipant(self.currentPartyId, userId)
end

function CrossExperienceVoiceManager:enableVoiceChanger(userId: number)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.ENABLE_PARTY_VOICE_CHANGER, {
		userId = userId,
	})
end

function CrossExperienceVoiceManager:disableVoiceChanger(userId: number)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.DISABLE_PARTY_VOICE_CHANGER, {
		userId = userId,
	})
end

function CrossExperienceVoiceManager:setVoicePack(voicePackName: string)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.SET_PARTY_VOICE_PACK, {
		voicePackName = voicePackName,
	})
end

function CrossExperienceVoiceManager:enableHearMyself(userId: number)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.ENABLE_PARTY_VOICE_CHANGER_FEEDBACK, {
		userId = userId,
	})
end

function CrossExperienceVoiceManager:disableHearMyself(userId: number)
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.DISABLE_PARTY_VOICE_CHANGER_FEEDBACK, {
		userId = userId,
	})
end

function CrossExperienceVoiceManager:blockVoiceParticipant(userId: number)
	if self.isConnected then
		self.cevEventManager:notify(CrossExperience.Constants.EVENTS.PARTY_VOICE_BLOCK_PARTICIPANT, {
			userId = userId,
		})

		self.voiceAnalytics:logPartyVoiceBlockParticipant(self.currentPartyId, userId)
	end
end

function CrossExperienceVoiceManager:unblockVoiceParticipant(userId: number)
	if self.isConnected then
		self.cevEventManager:notify(CrossExperience.Constants.EVENTS.PARTY_VOICE_UNBLOCK_PARTICIPANT, {
			userId = userId,
		})

		self.voiceAnalytics:logPartyVoiceUnblockParticipant(self.currentPartyId, userId)
	end
end

function CrossExperienceVoiceManager:dumpDebugData()
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.DEBUG_COMMAND, {
		name = "dump_session",
	})
end

function CrossExperienceVoiceManager:leave()
	ExperienceService:StopCrossExperience(CrossExperience.Constants.EXPERIENCE_TYPE_VOICE, {})

	if self.joinRequestPulseCheckId then
		clearTimeout(self.joinRequestPulseCheckId)
		self.joinRequestPulseCheckId = nil
	end

	self.voiceAnalytics:reset()
end

function CrossExperienceVoiceManager:rejoinVoice()
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.PARTY_VOICE_RECONNECT_REQUESTED, {})
end

function CrossExperienceVoiceManager:resetCEVMemStorage()
	self.currentCevJoinAttemptId = nil
	pcall(function()
		MemStorageService:RemoveItem(CEV_JOIN_ATTEMPT_ID_KEY)
	end)
end

function CrossExperienceVoiceManager:disconnect()
	self.isConnected = false
	self.currentPartyId = nil
	self.hasExperienceStarted = false
	self.shouldIgnoreMemoryWarning = false

	Logger:info("Disconnecting, resetting observers")
	self.observersInitialized = false

	if self.joinRequestPulseCheckId then
		clearTimeout(self.joinRequestPulseCheckId)
		self.joinRequestPulseCheckId = nil
	end

	persistenceMiddleware.clean()
end

function CrossExperienceVoiceManager:getAudioFocusService()
	if not audioFocusManagement then
		return nil
	end

	local success, result = pcall(function()
		return game:GetService("AudioFocusService")
	end)
	if not success or not result then
		return nil
	end

	return result
end

function CrossExperienceVoiceManager:getCurrentAudioContext()
	local audioFocusService = self:getAudioFocusService()
	if audioFocusService == nil then
		return -1
	end

	return audioFocusService:GetFocusedContextId()
end

function CrossExperienceVoiceManager:toggleAudioFocus()
	local audioFocusService = self:getAudioFocusService()
	if audioFocusService == nil then
		return
	end

	local registeredContexts = audioFocusService:GetRegisteredContexts()
	local flag, flag2 = false, false
	for k, _ in pairs(registeredContexts) do
		if k == AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID then
			flag = true
		end
		if k == AUDIO_FOCUS_MANAGEMENT.UGC.CONTEXT_ID then
			flag2 = true
		end
	end
	if not flag or not flag2 then
		return
	end

	local focusedContextId = audioFocusService:GetFocusedContextId()

	local CONTEXT_ID = focusedContextId == AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID
		and AUDIO_FOCUS_MANAGEMENT.UGC.CONTEXT_ID
		or AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID

	audioFocusService:AcquireFocus(CONTEXT_ID)
end

function CrossExperienceVoiceManager:muteAll(context: string?)
	if not GetFFlagEnableCrossExperienceVoiceCaptureMute() then
		return
	end
	if self.isConnected then
		self.cevEventManager:notify(CrossExperience.Constants.EVENTS.PARTY_VOICE_MUTE_ALL, {
			context = context,
		})
	end
end

function CrossExperienceVoiceManager:unmuteAll(context: string?)
	if not GetFFlagEnableCrossExperienceVoiceCaptureMute() then
		return
	end
	if self.isConnected then
		self.cevEventManager:notify(CrossExperience.Constants.EVENTS.PARTY_VOICE_UNMUTE_ALL, {
			context = context,
		})
	end
end

function CrossExperienceVoiceManager:signalCevReadinessSync()
	if not game:GetEngineFeature("CevReadinessSync") then
		return
	end
	self.cevEventManager:notify(CrossExperience.Constants.EVENTS.FOREGROUND_UI_READY, {})
end

CrossExperienceVoiceManager.default = CrossExperienceVoiceManager.new()
return CrossExperienceVoiceManager