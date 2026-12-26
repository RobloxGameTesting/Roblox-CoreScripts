local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local blockedStatusChangedEvent = BlockingUtility:GetBlockedStatusChangedEvent()
local default = require(script.Parent.Parent.VoiceChatServiceManager).default
local VoiceStateContext = require(RobloxGui.Modules.VoiceChat.VoiceStateContext)
local Constants = require(CorePackages.Workspace.Packages.VoiceChat).Constants
local VOICE_STATE = Constants.VOICE_STATE

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end
local userId = localPlayer and localPlayer.UserId or 0

local voiceChatState = if game:GetEngineFeature("VoiceChatSupported")
	then Enum.VoiceChatState
	else {
		Idle = 1,
		Joining = 2,
		JoiningRetry = 3,
		Joined = 4,
		Leaving = 5,
		Ended = 6,
		Failed = 7,
	}

local byVoiceState = {
	[voiceChatState.Idle] = VOICE_STATE.HIDDEN,
	[voiceChatState.Joining] = VOICE_STATE.CONNECTING,
	[voiceChatState.JoiningRetry] = VOICE_STATE.CONNECTING,
	[voiceChatState.Joined] = VOICE_STATE.MUTED,
	[voiceChatState.Leaving] = VOICE_STATE.MUTED,
	[voiceChatState.Ended] = VOICE_STATE.HIDDEN,
	[voiceChatState.Failed] = VOICE_STATE.ERROR,
}

local function mapVoiceChatStateToVoiceState(voiceState) -- 1 equivalent call inferred from this helper
	if not byVoiceState[voiceState] then
		return VOICE_STATE.MUTED
	end
	return byVoiceState[voiceState]
end

local function mapParticipantStateToVoiceState(data) -- 3 equivalent calls inferred from this helper
	local v = VOICE_STATE.INACTIVE
	if data.subscriptionFailed then
		v = VOICE_STATE.ERROR
	elseif not data.subscriptionCompleted then
		v = VOICE_STATE.CONNECTING
	elseif data.isMutedLocally then
		v = VOICE_STATE.LOCAL_MUTED
	elseif data.isMuted then
		v = VOICE_STATE.MUTED
	elseif data.isSignalActive then
		v = VOICE_STATE.TALKING
	end
	return v
end

local function useVoiceState(p, flag: boolean?, p2)
	local v = p2 and p2.voiceChatServiceManager or default
	local context = React.useContext(VoiceStateContext.Context)
	local state, setState = React.useState(VOICE_STATE.HIDDEN)

	React.useEffect(function()
		if not context.voiceEnabled or not p or flag then
			setState(VOICE_STATE.HIDDEN)
			return function() end
		end

		local number = tonumber(p)
		local text = tostring(p)

		local flag2 = userId == number
		local flag3
		local connections = {}
		local flag4 = false

		local function updateVoiceState(p) -- 10 equivalent calls inferred from this helper
			if not flag4 then
				setState(p)
			end
		end

		local function setVoiceEnabled(voiceState)
			local currentState = state

			if flag2 then
				currentState = mapVoiceChatStateToVoiceState(voiceState) -- inferred equivalent call
			else
				local participant = v.participants[text]
				if participant and not flag3 then
					currentState = mapParticipantStateToVoiceState(participant) -- inferred equivalent call
				end
			end

			if voiceState == voiceChatState.Failed then
				if not flag2 then
					currentState = VOICE_STATE.HIDDEN
				end
			elseif voiceState == voiceChatState.Joined and not v.localMuted and flag2 then
				if v.isTalking then
					currentState = VOICE_STATE.TALKING
				elseif v.localMuted then
					currentState = VOICE_STATE.MUTED
				else
					currentState = VOICE_STATE.INACTIVE
				end
			end
			updateVoiceState(currentState) -- inferred equivalent call
		end

		setVoiceEnabled(context.voiceState)

		delay(0, function()
			if flag4 then
				return
			end
			setVoiceEnabled(context.voiceState)

			if flag2 then
				table.insert(
					connections,
					v.talkingChanged.Event:Connect(function(flag)
						updateVoiceState(if flag then VOICE_STATE.TALKING else VOICE_STATE.INACTIVE) -- inferred equivalent call
					end)
				)

				table.insert(
					connections,
					v.muteChanged.Event:Connect(function(flag)
						updateVoiceState(if flag then VOICE_STATE.MUTED else VOICE_STATE.INACTIVE) -- inferred equivalent call
					end)
				)
			else
				table.insert(
					connections,
					v.participantsUpdate.Event:Connect(function(dict)
						local data = dict[text]
						if data and not flag3 then
							updateVoiceState(mapParticipantStateToVoiceState(data)) -- inferred equivalent call
						else
							updateVoiceState(VOICE_STATE.HIDDEN) -- inferred equivalent call
						end
					end)
				)

				table.insert(
					connections,
					v.participantLeft.Event:Connect(function(_, p)
						if p == number then
							updateVoiceState(VOICE_STATE.HIDDEN) -- inferred equivalent call
						end
					end)
				)

				table.insert(
					connections,
					v.participantJoined.Event:Connect(function(_, p)
						if p == number then
							updateVoiceState(VOICE_STATE.HIDDEN) -- inferred equivalent call
						end
					end)
				)

				table.insert(
					connections,
					blockedStatusChangedEvent:Connect(function(p, flag)
						if number == p then
							if flag then
								flag3 = true
								updateVoiceState(VOICE_STATE.HIDDEN) -- inferred equivalent call
								return
							end
							flag3 = nil
							local participant = v.participants[text]
							if participant then
								updateVoiceState(mapParticipantStateToVoiceState(participant)) -- inferred equivalent call
							else
								updateVoiceState(VOICE_STATE.HIDDEN) -- inferred equivalent call
							end
						end
					end)
				)
			end
		end)

		return function()
			flag4 = true

			delay(0, function()
				for _, connection in connections do
					connection:disconnect()
				end
			end)
		end
	end, { p, context.voiceState, flag == true })

	return state
end

return useVoiceState