local CrossExperience = script:FindFirstAncestor("CrossExperience")

local Constants = require(CrossExperience.Constants)
local Types = require(CrossExperience.Types)
local VOICE_STATUS = Constants.VOICE_STATUS

local set = {
	[VOICE_STATUS.ERROR_VOICE_INIT] = true,
	[VOICE_STATUS.ERROR_VOICE_SETUP] = true,
	[VOICE_STATUS.ERROR_VOICE_JOIN] = true,
	[VOICE_STATUS.ERROR_VOICE_MIC_REJECTED] = true,
	[VOICE_STATUS.ERROR_VOICE_MODERATED] = true,
	[VOICE_STATUS.ERROR_VOICE_FAILED] = true,
}

local set2 = {
	[VOICE_STATUS.ERROR_START_BACKGROUND_DM] = true,
	[VOICE_STATUS.ERROR_RCC_CONNECTING] = true,
	[VOICE_STATUS.ERROR_VOICE_DISCONNECTED] = true,
	[VOICE_STATUS.ERROR_RCC_TIMEOUT] = true,
	[VOICE_STATUS.ERROR_BACKGROUND_DM_LOAD_LOCALPLAYER_TIMEOUT] = true,
}
set[VOICE_STATUS.ERROR_VOICE_MIC_REJECTED] = nil

function isVoiceRetriableErrorByGameJoin(key): boolean
	if key == nil then
		return false
	end
	return set2[key] == true
end

function isMicPermissionsError(message): boolean
	if message == nil then
		return false
	end
	return message == VOICE_STATUS.ERROR_VOICE_MIC_REJECTED
end

function isVoiceRetriableErrorByVoiceJoin(key): boolean
	if key == nil then
		return false
	end
	return set[key] == true
end

function isVoiceRetriableError(message)
	return isVoiceRetriableErrorByGameJoin(message) or isVoiceRetriableErrorByVoiceJoin(message)
end

return {
	isVoiceRetriableError = isVoiceRetriableError,
	isVoiceRetriableErrorByGameJoin = isVoiceRetriableErrorByGameJoin,
	isVoiceRetriableErrorByVoiceJoin = isVoiceRetriableErrorByVoiceJoin,
	isMicPermissionsError = isMicPermissionsError,
}