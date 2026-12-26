local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Dictionary = require(parent.llama).Dictionary
local None = require(parent.llama).None
local Rodux = require(parent.Rodux)

local Actions = ExpChat.Actions
local VoiceParticipantToggleMuted = require(Actions.VoiceParticipantToggleMuted)
local VoiceParticipantAdded = require(Actions.VoiceParticipantAdded)
local VoiceParticipantRemoved = require(Actions.VoiceParticipantRemoved)

local v = {}
return Rodux.createReducer(v, {
	[VoiceParticipantAdded.name] = function(byUserId, p)
		local userId = p.userId
		local v = byUserId[userId] or false

		return Dictionary.set(byUserId, userId, v)
	end,

	[VoiceParticipantRemoved.name] = function(p, p2)
		return Dictionary.set(p, p2.userId, None)
	end,

	[VoiceParticipantToggleMuted.name] = function(byUserId, p)
		if byUserId[p.userId] ~= nil then
			return Dictionary.join(byUserId, { [p.userId] = p.isMuted })
		end
		return byUserId
	end,
})