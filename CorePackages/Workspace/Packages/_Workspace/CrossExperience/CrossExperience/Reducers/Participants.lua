local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)

local Rodux = dependencies.Rodux
local Cryo = dependencies.Cryo

local ParticipantAdded = require(CrossExperience.Actions).ParticipantAdded
local ParticipantRemoved = require(CrossExperience.Actions).ParticipantRemoved
local ParticipantIsActive = require(CrossExperience.Actions).ParticipantIsActive
local ParticipantIsInactive = require(CrossExperience.Actions).ParticipantIsInactive
local ParticipantWasMuted = require(CrossExperience.Actions).ParticipantWasMuted
local ParticipantWasUnmuted = require(CrossExperience.Actions).ParticipantWasUnmuted
local VoiceChangerWasEnabled = require(CrossExperience.Actions).VoiceChangerWasEnabled
local VoiceChangerWasDisabled = require(CrossExperience.Actions).VoiceChangerWasDisabled
local VoicePackWasSet = require(CrossExperience.Actions).VoicePackWasSet
local VoiceChangerFeedbackWasEnabled = require(CrossExperience.Actions).VoiceChangerFeedbackWasEnabled
local VoiceChangerFeedbackWasDisabled = require(CrossExperience.Actions).VoiceChangerFeedbackWasDisabled
local ParticipantAudioFocusChanged = require(CrossExperience.Actions).ParticipantAudioFocusChanged
local ExperienceJoined = require(CrossExperience.Actions).ExperienceJoined
local ExperienceLeft = require(CrossExperience.Actions).ExperienceLeft
local RestoreState = require(CrossExperience.Actions).RestoreState
local MuteParticipant = require(CrossExperience.Actions).MuteParticipant
local UnmuteParticipant = require(CrossExperience.Actions).UnmuteParticipant

local Types = require(CrossExperience.Types)
local Utils = require(CrossExperience.Utils)

local state = {
	participants = {},
	activeUserIds = {},
	publicVoiceFocusedUserIds = {},
}

local function fn(data) -- 1 equivalent call inferred from this helper
	if data then
		state.participants = Utils.stringMapToNumberMap(data.participants)
		state.activeUserIds = data.activeUserIds
		state.publicVoiceFocusedUserIds = Utils.stringMapToNumberMap(data.publicVoiceFocusedUserIds)
	end
	return state
end

return function(data)
	return Rodux.createReducer(fn(data), { -- inferred equivalent call
		[ParticipantAdded.name] = function(p, p2)
			local participant = p2.payload.participant
			if not p.participants[participant.userId] then
				local clone = table.clone(p.participants)
				clone[participant.userId] = participant

				return Cryo.Dictionary.join(p, { participants = clone })
			end

			return p
		end,

		[ParticipantRemoved.name] = function(data, p)
			local userId = p.payload.userId

			if data.participants[userId] then
				local clone = table.clone(data.participants)
				local clone2 = table.clone(data.activeUserIds)
				local publicVoiceFocusedUserIds = data.publicVoiceFocusedUserIds
				local index = table.find(clone2, userId)

				clone[userId] = nil

				if publicVoiceFocusedUserIds[userId] then
					publicVoiceFocusedUserIds = table.clone(data.publicVoiceFocusedUserIds)
					publicVoiceFocusedUserIds[userId] = nil
				end

				if index then
					table.remove(clone2, index)
				end

				return Cryo.Dictionary.join(data, {
					participants = clone,
					activeUserIds = clone2,
					publicVoiceFocusedUserIds = publicVoiceFocusedUserIds,
				})
			end
			return data
		end,

		[ParticipantWasMuted.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] then
				local participants = p.participants
				local activeUserIds = p.activeUserIds

				local index = table.find(activeUserIds, userId)

				if not participants[userId].isMuted then
					participants = table.clone(p.participants)
					participants[userId].isMuted = true
				end

				if index then
					activeUserIds = table.clone(p.activeUserIds)
					table.remove(activeUserIds, index)
				end

				return Cryo.Dictionary.join(p, {
					participants = participants,
					activeUserIds = activeUserIds,
				})
			end
			return p
		end,

		[ParticipantWasUnmuted.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] and p.participants[userId].isMuted then
				local clone = table.clone(p.participants)
				clone[userId].isMuted = false

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[VoiceChangerWasEnabled.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] then
				local clone = table.clone(p.participants)
				local clone2 = table.clone(p.participants[userId])

				clone2.isVoiceChangerActive = true
				clone[userId] = clone2

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[VoiceChangerWasDisabled.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] then
				local clone = table.clone(p.participants)
				local clone2 = table.clone(p.participants[userId])

				clone2.isVoiceChangerActive = false
				clone[userId] = clone2

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[VoicePackWasSet.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] then
				local clone = table.clone(p.participants)
				local clone2 = table.clone(p.participants[userId])

				clone2.selectedVoicePack = p2.payload.voicePackName or "None"
				clone[userId] = clone2

				return Cryo.Dictionary.union(p, { participants = clone })
			end
			return p
		end,

		[VoiceChangerFeedbackWasEnabled.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] then
				local clone = table.clone(p.participants)
				local clone2 = table.clone(p.participants[userId])

				clone2.isVoiceChangerHearMyselfActive = true
				clone[userId] = clone2

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[VoiceChangerFeedbackWasDisabled.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] then
				local clone = table.clone(p.participants)
				local clone2 = table.clone(p.participants[userId])

				clone2.isVoiceChangerHearMyselfActive = false
				clone[userId] = clone2

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[ParticipantIsActive.name] = function(p, p2)
			local userId = p2.payload.userId
			local clone = table.clone(p.activeUserIds)
			local index = table.find(clone, userId)
			if index then
				if index ~= #clone then
					table.remove(clone, index)
					table.insert(clone, userId)
				end
			else
				table.insert(clone, userId)
			end

			return Cryo.Dictionary.join(p, { activeUserIds = clone })
		end,

		[ParticipantIsInactive.name] = function(p, p2)
			local userId = p2.payload.userId
			local index = table.find(p.activeUserIds, userId)
			if index then
				local clone = table.clone(p.activeUserIds)
				table.remove(clone, index)
				return Cryo.Dictionary.join(p, { activeUserIds = clone })
			end
			return p
		end,

		[ExperienceJoined.name] = function(p, p2)
			local payload = p2.payload
			if payload.participants and payload.activeUserIds then
				return Cryo.Dictionary.join(p, {
					participants = payload.participants,
					activeUserIds = payload.activeUserIds,
					publicVoiceFocusedUserIds = payload.publicVoiceFocusedUserIds,
				})
			end
			return p
		end,

		[RestoreState.name] = function(p, p2)
			if p2.payload.Participants then
				return Cryo.Dictionary.join({}, p2.payload.Participants)
			end
			return p
		end,

		[ParticipantAudioFocusChanged.name] = function(p, p2)
			local payload = p2.payload
			local contextIds = payload.contextIds

			local clone = table.clone(p.publicVoiceFocusedUserIds)

			if contextIds then
				for k, contextId in pairs(contextIds) do
					local key = tonumber(k)
					if key then
						if contextId == 1 then
							clone[key] = true
						else
							clone[key] = nil
						end
					end
				end
			end

			return Cryo.Dictionary.join(p, { publicVoiceFocusedUserIds = clone })
		end,

		[MuteParticipant.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] and not p.participants[userId].isMutedLocally then
				local clone = table.clone(p.participants)
				clone[userId].isMutedLocally = true

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[UnmuteParticipant.name] = function(p, p2)
			local userId = p2.payload.userId
			if p.participants[userId] and p.participants[userId].isMutedLocally == true then
				local clone = table.clone(p.participants)
				clone[userId].isMutedLocally = false

				return Cryo.Dictionary.join(p, { participants = clone })
			end
			return p
		end,

		[ExperienceLeft.name] = function()
			return {
				participants = {},
				activeUserIds = {},
				publicVoiceFocusedUserIds = {},
			}
		end,
	})
end