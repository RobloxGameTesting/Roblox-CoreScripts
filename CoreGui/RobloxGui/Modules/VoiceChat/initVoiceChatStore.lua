local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Players = game:GetService("Players")

local FFlagEnableVoiceChatStorybookFix = require(RobloxGui.Modules.Flags.FFlagEnableVoiceChatStorybookFix)
local GetFFlagLocalMutedNilFix = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagLocalMutedNilFix

local VoiceEnabledChanged = require(script.Parent.Actions.VoiceEnabledChanged)
local VoiceStateChanged = require(script.Parent.Actions.VoiceStateChanged)
local ParticipantAdded = require(script.Parent.Actions.ParticipantAdded)
local ParticipantRemoved = require(script.Parent.Actions.ParticipantRemoved)
local PlayerRemoved = require(script.Parent.Actions.PlayerRemoved)

local default = require(script.Parent.VoiceChatServiceManager).default
local Constants = require(CorePackages.Workspace.Packages.VoiceChat).Constants
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local logger = require(RobloxGui.Modules.VoiceChat.Logger)(script.Name)

local VOICE_STATE = if FFlagEnableVoiceChatStorybookFix() then Constants.VOICE_STATE else default.VOICE_STATE

local function shorten(userId): string -- 3 equivalent calls inferred from this helper
	return "..." .. string.sub(tostring(userId), -4)
end

local byState

local function setVoiceEnabled(state, object)
	local userId = tostring(Players.LocalPlayer.UserId)
	object:dispatch(VoiceEnabledChanged(state ~= Enum.VoiceChatState.Ended))

	if byState[state] then
		object:dispatch(VoiceStateChanged(userId, byState[state]))
	else
		logger:warning("LOCAL_STATE_MAP does not exist for {} state", state)
		object:dispatch(VoiceStateChanged(userId, VOICE_STATE.MUTED))
	end

	if state == Enum.VoiceChatState.Failed then
		for _, player in pairs(Players:GetPlayers()) do
			local userId2 = tostring(player.UserId)
			if player ~= Players.LocalPlayer then
				object:dispatch(VoiceStateChanged(userId2, VOICE_STATE.HIDDEN))
			end
		end
	elseif state == Enum.VoiceChatState.Joined then
		local v
		if GetFFlagLocalMutedNilFix then
			v = default.localMuted == false
		else
			v = not default.localMuted
		end
		if v then
			object:dispatch(VoiceStateChanged(userId, VOICE_STATE.INACTIVE))
		end
	end
end

local function fn(object)
	byState = {
		[Enum.VoiceChatState.Idle] = VOICE_STATE.HIDDEN,
		[Enum.VoiceChatState.Joining] = VOICE_STATE.CONNECTING,
		[Enum.VoiceChatState.JoiningRetry] = VOICE_STATE.CONNECTING,
		[Enum.VoiceChatState.Joined] = VOICE_STATE.MUTED,
		[Enum.VoiceChatState.Leaving] = VOICE_STATE.MUTED,
		[Enum.VoiceChatState.Ended] = VOICE_STATE.HIDDEN,
		[Enum.VoiceChatState.Failed] = VOICE_STATE.ERROR,
	}

	local service = default:getService()
	if not service then
		logger:debug("VoiceChatService is not available")
		return
	end

	local userId = Players.LocalPlayer.UserId

	for _, player in pairs(Players:GetPlayers()) do
		logger:trace("Adding existing player {}", shorten(player.UserId)) -- inferred equivalent call
		object:dispatch(ParticipantAdded(tostring(player.UserId)))
	end
	Players.PlayerAdded:Connect(function(player)
		logger:trace("Adding joining player {}", shorten(player.UserId)) -- inferred equivalent call
		object:dispatch(ParticipantAdded(tostring(player.userId)))
	end)

	Players.PlayerRemoving:Connect(function(player)
		logger:trace("Removing player {}", shorten(player.UserId)) -- inferred equivalent call

		object:dispatch(PlayerRemoved(tostring(player.userId)))
		object:dispatch(ParticipantRemoved(tostring(player.userId)))
	end)

	object:dispatch(VoiceStateChanged(userId, VOICE_STATE.HIDDEN))
	default.muteChanged.Event:Connect(function(p)
		logger:debug("Mute changed to {}", p)
		object:dispatch(VoiceStateChanged(userId, p and VOICE_STATE.MUTED or VOICE_STATE.INACTIVE))
	end)

	default.participantsUpdate.Event:Connect(function(items)
		for k, item in pairs(items) do
			local v = VOICE_STATE.INACTIVE
			if item.subscriptionFailed then
				v = VOICE_STATE.ERROR
			elseif not item.subscriptionCompleted then
				v = VOICE_STATE.CONNECTING
			elseif item.isMutedLocally then
				v = VOICE_STATE.LOCAL_MUTED
			elseif item.isMuted then
				v = VOICE_STATE.MUTED
			elseif item.isSignalActive then
				v = VOICE_STATE.TALKING
			end
			logger:trace("Participant update for {}, voice state {}", k, v)
			object:dispatch(VoiceStateChanged(k, v))
		end
	end)

	default.talkingChanged.Event:Connect(function(flag)
		if flag then
			object:dispatch(VoiceStateChanged(userId, VOICE_STATE.TALKING))
		else
			object:dispatch(VoiceStateChanged(userId, VOICE_STATE.INACTIVE))
		end
	end)

	local blockedStatusChangedEvent = BlockingUtility:GetBlockedStatusChangedEvent()
	blockedStatusChangedEvent:Connect(function(p, flag)
		if flag then
			object:dispatch(ParticipantRemoved(tostring(p)))
		else
			object:dispatch(ParticipantAdded(tostring(p)))
		end
	end)

	logger:debug("Initial voice state is {}", service.VoiceChatState)
	setVoiceEnabled(service.VoiceChatState, object)
	service.StateChanged:Connect(function(_, newState)
		logger:debug("Voice state changed to {}", newState)
		setVoiceEnabled(newState, object)
	end)
end

return function(object)
	if game:GetEngineFeature("VoiceChatSupported") then
		default:asyncInit()
			:andThen(function()
				default:SetupParticipantListeners()
				fn(object)
			end)
			:catch(function()
				logger:warning("Failed to init VoiceChatServiceManager")
			end)
	end
end