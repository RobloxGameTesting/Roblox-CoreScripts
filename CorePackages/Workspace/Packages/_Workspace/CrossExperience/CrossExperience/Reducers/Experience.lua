local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)

local Rodux = dependencies.Rodux
local Cryo = dependencies.Cryo
local SharedFlags = dependencies.SharedFlags

local ExperienceJoined = require(CrossExperience.Actions).ExperienceJoined
local ExperienceLeft = require(CrossExperience.Actions).ExperienceLeft
local RestoreState = require(CrossExperience.Actions).RestoreState
local VoiceStatusChanged = require(CrossExperience.Actions).VoiceStatusChanged

local Types = require(CrossExperience.Types)
local Constants = require(CrossExperience.Constants)

local FStringTimeoutLoadingLocalPlayerInBackgroundDM = SharedFlags.FStringTimeoutLoadingLocalPlayerInBackgroundDM

local VOICE_STATUS = Constants.VOICE_STATUS

local v = {
	jobId = nil,
	gameId = nil,
	placeId = nil,
	voiceStatus = VOICE_STATUS.DISCONNECTED,
	voiceChannelId = nil,
	voiceSessionId = nil,
}

local function isAllowedVoiceStatusTransition(voiceStatus, status): boolean -- 1 equivalent call inferred from this helper
	if SharedFlags.GetFFlagFixPartyVoiceGetPermissions() and voiceStatus == VOICE_STATUS.ERROR_VOICE_MIC_REJECTED then
		return status == VOICE_STATUS.VOICE_CONNECTING
	end
	return voiceStatus ~= status
end

return function(p)
	return Rodux.createReducer(p or v, {
		[ExperienceJoined.name] = function(p, p2)
			local payload = p2.payload
			return Cryo.Dictionary.join(p, {
				jobId = payload.jobId,
				gameId = payload.gameId,
				placeId = payload.placeId,
			})
		end,

		[ExperienceLeft.name] = function(p)
			local voiceStatus = p.voiceStatus
			local voiceStatus2 = p.voiceStatus

			if
				voiceStatus ~= Constants.VOICE_STATUS.ERROR_VOICE_DISCONNECTED
				and voiceStatus ~= Constants.VOICE_STATUS.ERROR_START_BACKGROUND_DM
				and voiceStatus ~= Constants.VOICE_STATUS.ERROR_RCC_CONNECTING
				and voiceStatus ~= Constants.VOICE_STATUS.ERROR_RCC_TIMEOUT
				and (
					FStringTimeoutLoadingLocalPlayerInBackgroundDM == Constants.LOCAL_PLAYER_LOADING_TIMEOUT_ENUM.Disable
					or voiceStatus ~= Constants.VOICE_STATUS.ERROR_BACKGROUND_DM_LOAD_LOCALPLAYER_TIMEOUT
				)
			then
				voiceStatus2 = Constants.VOICE_STATUS.DISCONNECTED
			end

			return {
				jobId = nil,
				gameId = nil,
				placeId = nil,
				voiceChannelId = nil,
				voiceSessionId = nil,
				voiceStatus = voiceStatus2,
			}
		end,

		[RestoreState.name] = function(p, p2)
			if p2.payload.Experience then
				return Cryo.Dictionary.join({}, p2.payload.Experience)
			end
			return p
		end,

		[VoiceStatusChanged.name] = function(p, p2)
			if isAllowedVoiceStatusTransition(p.voiceStatus, p2.payload.status) then -- inferred equivalent call
				local joined = Cryo.Dictionary.join(p, { voiceStatus = p2.payload.status })

				if p2.payload.status == VOICE_STATUS.VOICE_CONNECTED then
					joined = Cryo.Dictionary.join(joined, {
						voiceChannelId = p2.payload.voiceChannelId,
						voiceSessionId = p2.payload.voiceSessionId,
					})
				end
				return joined
			end
			return p
		end,
	})
end