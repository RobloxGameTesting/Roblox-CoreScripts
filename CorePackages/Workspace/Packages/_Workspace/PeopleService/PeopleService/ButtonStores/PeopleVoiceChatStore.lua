local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local VoiceChatService = game:GetService("VoiceChatService")

local Package = script.Parent.Parent
local parent = Package.Parent

local Signals = require(parent.Signals)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local VoiceChat = Modules:WaitForChild("VoiceChat")
local Flags = Modules:WaitForChild("Flags")

local default = require(VoiceChat:WaitForChild("VoiceChatServiceManager")).default
local Constants = require(VoiceChat:WaitForChild("Constants"))
local VOICE_STATE = Constants.VOICE_STATE

local ExpChat = require(parent.ExpChat)
local voiceStore = ExpChat.Stores.GetVoiceStore(false)

local result = require(parent.CoreScriptsInitializer).CoreLogger:new(script.Name)

local GetFFlagVoiceChatUILogging = require(Flags:WaitForChild("GetFFlagVoiceChatUILogging"))
local GetFFlagAddPeoplePageCardLayout = require(Package.Flags).GetFFlagAddPeoplePageCardLayout

local FFlagVoiceVolumeControlsPerUserPlayerListButton = require(Package.Flags).FFlagVoiceVolumeControlsPerUserPlayerListButton
local FFlagVoiceVolumeControlsPerUserPlayerGridMenu = require(Package.Flags).FFlagVoiceVolumeControlsPerUserPlayerGridMenu
local FFlagVoiceChatVolumePerUserMuteVolumeSync = require(Package.Flags).FFlagVoiceChatVolumePerUserMuteVolumeSync

local FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry = require(Package.Flags).FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry

local VoiceVolumeControlsEligibility = require(parent.VoiceChatCore).VoiceVolumeControlsEligibility

local defineFastFlag = game:DefineFastFlag("LuaFlagVoiceChatDisableSubscribeRetryForMultistream", true)

local voiceChatMultistreamSubscriptionsEnabled = game:GetEngineFeature("VoiceChatMultistreamSubscriptionsEnabled")

local PackageConstants = require(Package.Constants)
local FRAME_BUFFER = PackageConstants.VOICE_CHAT.MIC_ANIMATION.FRAME_BUFFER
local icons = PackageConstants.VOICE_CHAT.ICONS
local VOICE_VOLUME = PackageConstants.VOICE_CHAT.VOICE_VOLUME

local playerMuteStatusIcons = default.PlayerMuteStatusIcons

local function createPeopleVoiceChatStore()
	local signal, fn = Signals.createSignal(false)
	local signal2, fn2 = Signals.createSignal(false)
	local signal3, fn3 = Signals.createSignal(nil)
	local signal4, fn4 = Signals.createSignal(false)

	local signal5, fn5
	if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
		signal5, fn5 = Signals.createSignal(false)
	end

	local connections = if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu
		then {}
		else nil

	local fn6

	local signal6, fn7 = Signals.createSignal(0)
	local signal7, fn8 = Signals.createSignal(0)

	local count = 0

	local renderSteppedConnection

	local function startMicAnimation() -- 2 equivalent calls inferred from this helper
		if renderSteppedConnection then
			return
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local result = signal4(false)
			if result then
				count += 1
				if count > FRAME_BUFFER then
					local randomValue = math.random()
					fn7(randomValue)
					count = 0
				end
			else
				count += 1
				if count > FRAME_BUFFER then
					local randomValue = math.random()
					fn8(randomValue)
					count = 0
				end
			end
		end)
	end

	local function stopMicAnimation() -- 3 equivalent calls inferred from this helper
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end

	local function getMuteSelfIcon()
		return Signals.createComputed(function(p)
			local result = signal3(p)
			local result2 = signal4(p)

			if result == nil then
				return playerMuteStatusIcons.Loading
			elseif result then
				return playerMuteStatusIcons.MicOff
			elseif result2 then
				return (default:GetIcon("Unmuted" .. tostring(math.floor(0.5 + 5 * signal6(p)) * 20), "MicLight"))
			end
			return playerMuteStatusIcons.MicOn
		end)
	end

	local computed = Signals.createComputed(function(p)
		if not signal(p) or not default.voiceUIVisible then
			return false
		end

		local voiceParticipants = voiceStore.getVoiceParticipants(p)
		if not voiceParticipants then
			return false
		end

		local flag = true
		for k, voiceParticipant in pairs(voiceParticipants) do
			local userId = tonumber(k)

			if
				userId
				and Players.LocalPlayer
				and userId ~= Players.LocalPlayer.UserId
				and voiceParticipant ~= VOICE_STATE.LOCAL_MUTED
			then
				flag = false
				break
			end
		end

		return flag
	end)

	local fn9
	if FFlagVoiceChatVolumePerUserMuteVolumeSync then
		fn9 = function(p: number, flag: boolean)
			local userId = tonumber(p)
			if not userId then
				return
			end

			local coreVoiceManager = default.coreVoiceManager
			if not flag and coreVoiceManager and coreVoiceManager.muteAll then
				coreVoiceManager.muteAll = false
				if coreVoiceManager.muteAllChanged then
					coreVoiceManager.muteAllChanged:Fire(false)
				end

				local userIds = {}
				local localPlayer = Players.LocalPlayer
				for _, player in Players:GetPlayers() do
					if localPlayer and player.UserId ~= localPlayer.UserId and player.UserId ~= userId then
						table.insert(userIds, player.UserId)
					end
				end
				if #userIds > 0 then
					default:ToggleMuteSome(
						userIds,
						true,
						Constants.VOICE_GROUP_TYPE.ALL,
						Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU
					)
				end
			end

			default:ToggleMuteSome(
				{ userId },
				flag,
				Constants.VOICE_GROUP_TYPE.ALL,
				Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU
			)

			if not flag then
				local player = Players:GetPlayerByUserId(userId)
				if player and player.VoiceChatVolume == VOICE_VOLUME.MIN then
					player.VoiceChatVolume = VOICE_VOLUME.DEFAULT
				end
			end
		end
	end

	local function toggleMuteAll()
		if not signal(false) then
			return
		end

		local flag = not computed(false)
		default:MuteAll(flag, Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU)

		if FFlagVoiceChatVolumePerUserMuteVolumeSync and not flag then
			local localPlayer = Players.LocalPlayer
			for _, player in Players:GetPlayers() do
				if
					localPlayer
					and player.UserId ~= localPlayer.UserId
					and player.VoiceChatVolume == VOICE_VOLUME.MIN
				then
					player.VoiceChatVolume = VOICE_VOLUME.DEFAULT
				end
			end
		end
	end

	local function toggleMuteSelf()
		if not signal(false) then
			return
		end

		default:ToggleMic("InGameMenuPlayers")
	end

	local function SubscribeRetry(p: number)
		if not signal(false) then
			return
		end

		default:SubscribeRetry(p)
	end

	local function getPlayerMuteState(p: number)
		return Signals.createComputed(function(p2): boolean
			local result = voiceStore.getOrCreateVoiceState(p)(p2)
			if not result then
				return false
			end

			return result == VOICE_STATE.LOCAL_MUTED or result == VOICE_STATE.MUTED
		end)
	end

	local function togglePlayerMute(p: number)
		if not signal(false) then
			return
		end

		if not signal2(false) then
			return
		end

		local participant = default.participants[tostring(p)]
		if participant and participant.subscriptionCompleted then
			if FFlagVoiceChatVolumePerUserMuteVolumeSync and fn9 then
				local result = voiceStore.getOrCreateVoiceState(p)(false)
				local flag = result == VOICE_STATE.LOCAL_MUTED
				fn9(p, not flag)
			else
				default:ToggleMutePlayer(
					tonumber(p),
					Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU
				)
			end
		elseif participant and participant.subscriptionFailed then
			if defineFastFlag then
				if not voiceChatMultistreamSubscriptionsEnabled then
					default:SubscribeRetry(p)
				end
			else
				default:SubscribeRetry(p)
			end
		elseif FFlagVoiceChatVolumePerUserMuteVolumeSync and fn9 then
			local result = voiceStore.getOrCreateVoiceState(p)(false)
			local flag = result == VOICE_STATE.LOCAL_MUTED
			fn9(p, not flag)
		else
			default:ToggleMutePlayer(
				tonumber(p),
				Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU
			)
		end
	end

	local function getPlayerShouldShowMuteButton(userId: number)
		return Signals.createComputed(function(p): boolean
			if not signal2(p) or Players.LocalPlayer and userId == Players.LocalPlayer.UserId then
				return false
			end

			local result = voiceStore.getOrCreateVoiceState(userId)(p)
			return result ~= nil
		end)
	end

	local function getPlayerAnimatedIcon(p: number)
		return Signals.createComputed(function(p2)
			local result = voiceStore.getOrCreateVoiceState(p)(p2)
			if not result then
				return icons.DEFAULT_SPEAKER
			end

			if result == VOICE_STATE.LOCAL_MUTED or result == VOICE_STATE.MUTED then
				return icons.MUTED_SPEAKER
			elseif result == VOICE_STATE.TALKING then
				local result2 = signal7(p2)
				local v = math.floor(0.5 + 5 * result2) * 20
				return string.format(icons.ANIMATED_SPEAKER_FORMAT, v)
			end

			return icons.DEFAULT_SPEAKER
		end)
	end

	local function getPlayerIsLocalMuted(userId: number) -- 1 equivalent call inferred from this helper
		return Signals.createComputed(function(p): boolean
			if not userId then
				return false
			end

			local result = voiceStore.getOrCreateVoiceState(userId)(p)
			return result == VOICE_STATE.LOCAL_MUTED
		end)
	end

	local fn10 = if GetFFlagAddPeoplePageCardLayout()
		then function(p: number)
			return Signals.createComputed(function(p2): boolean
				local result = voiceStore.getOrCreateVoiceState(p)(p2)
				return result == VOICE_STATE.TALKING
			end)
		end
		else nil

	local function updateVolumeControlEligibility(p)
		if not game:IsLoaded() then
			fn5(false)
			return
		end

		local service = default:getService()
		local voiceChatState = p or service and service.VoiceChatState
		local isJoined = voiceChatState == Enum.VoiceChatState.Joined
		fn5(
			VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(isJoined, VoiceChatService.UseNewAudioApi)
		)
	end

	local function initializeVoiceChat()
		if not game:GetEngineFeature("VoiceChatSupported") then
			return
		end

		default:asyncInit()
			:andThen(function()
				fn(true)
				default:SetupParticipantListeners()

				for k, _ in pairs(default.participants) do
					local localPlayer = Players.LocalPlayer
					if localPlayer and k ~= tostring(localPlayer.UserId) then
						voiceStore.handleVoiceParticipantAdded(k)
					end
				end

				if default.participants and next(default.participants) then
					voiceStore.handleVoiceParticipantsChanged(default.participants)
				end

				default.muteChanged.Event:Connect(function(p)
					fn3(p)
				end)

				default.talkingChanged.Event:Connect(function(p)
					fn4(p)
				end)

				fn3(default.localMuted)
				fn4(default.isTalking)

				default.participantsUpdate.Event:Connect(function(p)
					voiceStore.handleVoiceParticipantsChanged(p)
				end)

				default.participantJoined.Event:Connect(function(_, p)
					voiceStore.handleVoiceParticipantAdded(tostring(p))
				end)

				default.participantLeft.Event:Connect(function(_, p)
					voiceStore.handleVoiceParticipantRemoved(tostring(p))
				end)

				default.showVoiceUI.Event:Connect(function()
					fn2(true)
					startMicAnimation() -- inferred equivalent call
				end)

				default.hideVoiceUI.Event:Connect(function()
					fn2(false)
					stopMicAnimation() -- inferred equivalent call
				end)

				if default.voiceUIVisible then
					fn2(true)
				end
				startMicAnimation() -- inferred equivalent call

				if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
					local connections2 = connections

					fn6 = function(_, p)
						updateVolumeControlEligibility(p)
					end
					default:subscribe("OnStateChanged", fn6)

					local function subscribeToEligibilityProperty(propertyName: string) -- 2 equivalent calls inferred from this helper
						local success, result = pcall(function()
							return VoiceChatService:GetPropertyChangedSignal(propertyName):Connect(function()
								updateVolumeControlEligibility()
							end)
						end)
						if success then
							table.insert(connections2, result)
						end
					end

					subscribeToEligibilityProperty("UseNewAudioApi") -- inferred equivalent call
					subscribeToEligibilityProperty("EnableVoiceVolumeControls") -- inferred equivalent call

					if game:IsLoaded() then
						updateVolumeControlEligibility()
					else
						table.insert(connections2, game.Loaded:Connect(updateVolumeControlEligibility))
					end
				end
			end)
			:catch(function(_)
				if GetFFlagVoiceChatUILogging() then
					result:warning("Failed to init VoiceChatServiceManager")
				end
				stopMicAnimation() -- inferred equivalent call
			end)
	end

	local function getPlayerVoiceVolume(userId: number) -- 2 equivalent calls inferred from this helper
		if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
			local player = Players:GetPlayerByUserId(userId)
			if player then
				if
					FFlagVoiceChatVolumePerUserMuteVolumeSync
					and voiceStore.getOrCreateVoiceState(userId)(false) == VOICE_STATE.LOCAL_MUTED
				then
					return VOICE_VOLUME.MIN
				end

				return player.VoiceChatVolume
			end
		end

		return VOICE_VOLUME.DEFAULT
	end

	local function subscribePlayerVoiceVolume(userId: number, callback)
		if
			not FFlagVoiceVolumeControlsPerUserPlayerListButton
			and not FFlagVoiceVolumeControlsPerUserPlayerGridMenu
		then
			return function() end
		end
		local player = Players:GetPlayerByUserId(userId)
		if not player then
			return function() end
		end
		local voiceChatVolumeChangedConnection = player:GetPropertyChangedSignal("VoiceChatVolume"):Connect(function()
			callback(getPlayerVoiceVolume(userId)) -- inferred equivalent call
		end)

		local effect
		if FFlagVoiceChatVolumePerUserMuteVolumeSync then
			local playerIsLocalMuted = getPlayerIsLocalMuted(userId) -- inferred equivalent call
			effect = Signals.createEffect(function(p)
				playerIsLocalMuted(p)
				callback(getPlayerVoiceVolume(userId)) -- inferred equivalent call
			end)
		end

		return function()
			voiceChatVolumeChangedConnection:Disconnect()
			if effect then
				effect()
			end
		end
	end

	local function setPlayerVoiceVolume(userId: number, voiceChatVolume: number)
		if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
			local player = Players:GetPlayerByUserId(userId)
			if not player then
				return
			end
			if FFlagVoiceChatVolumePerUserMuteVolumeSync and fn9 then
				local flag = voiceStore.getOrCreateVoiceState(userId)(false) == VOICE_STATE.LOCAL_MUTED
				local voiceChatVolume2 = math.clamp(voiceChatVolume, VOICE_VOLUME.MIN, VOICE_VOLUME.MAX)
				if voiceChatVolume2 == VOICE_VOLUME.MIN then
					player.VoiceChatVolume = VOICE_VOLUME.MIN
					if not flag then
						fn9(userId, true)
					end
				else
					player.VoiceChatVolume = voiceChatVolume2
					if flag then
						fn9(userId, false)
					end
				end
			else
				player.VoiceChatVolume = math.clamp(voiceChatVolume, VOICE_VOLUME.MIN, VOICE_VOLUME.MAX)
			end
		end
	end

	local function getVoiceSessionId()
		local sessionId
		local success = pcall(function()
			sessionId = default:GetSessionId()
		end)
		if success and sessionId ~= nil and sessionId ~= "" then
			return sessionId
		end
		return nil
	end

	local function cleanup()
		stopMicAnimation() -- inferred equivalent call
		if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
			if fn6 then
				default:unsubscribe("OnStateChanged", fn6)
				fn6 = nil
			end

			for _, connection in connections do
				connection:Disconnect()
			end
			table.clear(connections)
		end
	end

	initializeVoiceChat()

	if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then
		require(Package.Analytics.PerUserVoiceVolumeSessionLifecycle).ensureStarted()
	end

	return {
		voiceChatServiceConnected = signal,
		voiceUIVisible = signal2,
		allPlayersMuted = computed,
		voiceParticipants = voiceStore.getVoiceParticipants,
		localMuted = signal3,
		localTalking = signal4,
		toggleMuteAll = toggleMuteAll,
		toggleMuteSelf = toggleMuteSelf,
		SubscribeRetry = SubscribeRetry,
		getPlayerMuteState = getPlayerMuteState,
		togglePlayerMute = togglePlayerMute,
		getPlayerShouldShowMuteButton = getPlayerShouldShowMuteButton,
		getPlayerAnimatedIcon = getPlayerAnimatedIcon,
		getPlayerIsLocalMuted = getPlayerIsLocalMuted,
		getPlayerIsTalking = if GetFFlagAddPeoplePageCardLayout() then fn10 else nil,
		getMuteSelfIcon = getMuteSelfIcon,
		getShowVolumeControl = if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu
			then signal5
			else nil,

		getPlayerVoiceVolume = if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu
			then getPlayerVoiceVolume
			else nil,

		subscribePlayerVoiceVolume = if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu
			then subscribePlayerVoiceVolume
			else nil,

		setPlayerVoiceVolume = if FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu
			then setPlayerVoiceVolume
			else nil,

		getVoiceSessionId = if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry and (FFlagVoiceVolumeControlsPerUserPlayerListButton or FFlagVoiceVolumeControlsPerUserPlayerGridMenu)
			then getVoiceSessionId
			else nil,

		cleanup = cleanup,
	}
end

return createPeopleVoiceChatStore()