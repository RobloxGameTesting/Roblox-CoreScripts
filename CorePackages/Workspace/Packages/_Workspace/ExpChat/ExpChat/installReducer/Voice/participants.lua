local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Dictionary = require(parent.llama).Dictionary
local None = require(parent.llama).None
local Rodux = require(parent.Rodux)

local VOICE_STATE = require(parent.VoiceChat).Constants.VOICE_STATE
local Actions = ExpChat.Actions
local VoiceParticipantAdded = require(Actions.VoiceParticipantAdded)
local VoiceParticipantRemoved = require(Actions.VoiceParticipantRemoved)
local VoiceStateChanged = require(Actions.VoiceStateChanged)
local VoiceParticipantsChanged = require(Actions.VoiceParticipantsChanged)

local v = {}
return Rodux.createReducer(v, {
	[VoiceParticipantAdded.name] = function(byUserId, p)
		local userId = p.userId
		local v = byUserId[userId] or "Hidden"

		return Dictionary.join(byUserId, { [userId] = v })
	end,

	[VoiceParticipantRemoved.name] = function(p, p2)
		return Dictionary.join(p, { [p2.userId] = None })
	end,

	[VoiceParticipantsChanged.name] = function(p, p2)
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
			return Dictionary.join(byUserId, { [p.userId] = p.newState })
		end
		return byUserId
	end,
})