local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local FFlagEnableVoiceChatStorybookFix = require(RobloxGui.Modules.Flags.FFlagEnableVoiceChatStorybookFix)

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)

local VOICE_STATE = if FFlagEnableVoiceChatStorybookFix()
	then require(CorePackages.Workspace.Packages.VoiceChat).Constants.VOICE_STATE
	else require(script.Parent.Parent.VoiceChatServiceManager).default.VOICE_STATE

local ParticipantAdded = require(script.Parent.Parent.Actions.ParticipantAdded)
local ParticipantRemoved = require(script.Parent.Parent.Actions.ParticipantRemoved)
local VoiceStateChanged = require(script.Parent.Parent.Actions.VoiceStateChanged)
local VoiceEnabledChanged = require(script.Parent.Parent.Actions.VoiceEnabledChanged)
local ParticipantsChanged = require(script.Parent.Parent.Actions.ParticipantsChanged)

local reducer = Rodux.createReducer(
	{},
	{
		[VoiceEnabledChanged.name] = function(p, p2)
			return Cryo.Dictionary.join(p, { voiceEnabled = p2.enabled })
		end,

		[ParticipantAdded.name] = function(hiddens, p)
			local userId = p.userId
			local hidden = hiddens[userId] or VOICE_STATE.HIDDEN

			return Cryo.Dictionary.join(hiddens, { [userId] = hidden })
		end,

		[ParticipantRemoved.name] = function(p, p2)
			return Cryo.Dictionary.join(p, { [p2.userId] = Cryo.None })
		end,

		[ParticipantsChanged.name] = function(p, p2)
			local newParticipants = p2.newParticipants
			local clone = table.clone(p)
			for k, newParticipant in newParticipants do
				local v = VOICE_STATE.INACTIVE
				if not newParticipant.subscriptionCompleted then
					v = VOICE_STATE.CONNECTING
				elseif newParticipant.isMutedLocally then
					v = VOICE_STATE.LOCAL_MUTED
				elseif newParticipant.isMuted then
					v = VOICE_STATE.MUTED
				elseif newParticipant.isSignalActive then
					v = VOICE_STATE.TALKING
				end
				clone[tostring(k)] = v
			end
			return clone
		end,

		[VoiceStateChanged.name] = function(byUserId, p)
			if byUserId[p.userId] then
				return Cryo.Dictionary.join(byUserId, { [p.userId] = p.newState })
			end
			return byUserId
		end,
	}
)

return reducer