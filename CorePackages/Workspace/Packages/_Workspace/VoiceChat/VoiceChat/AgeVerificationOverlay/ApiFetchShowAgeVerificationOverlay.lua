local VoiceChat = script:FindFirstAncestor("VoiceChat")
local GetShowAgeVerificationOverlay = require(VoiceChat.AgeVerificationOverlay.GetShowAgeVerificationOverlay)
local SetShowAgeVerificationOverlay = require(VoiceChat.AgeVerificationOverlay.SetShowAgeVerificationOverlay)

local parent = VoiceChat.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch
local mutedError = require(parent.Loggers).mutedError

local Logging = require(parent.AppCommonLib).Logging

local ApiFetchShowAgeVerificationOverlay = {}

local function keyMapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.showageverificationoverlay." .. p
end

ApiFetchShowAgeVerificationOverlay.KeyMapper = keyMapper

function ApiFetchShowAgeVerificationOverlay.Fetch(p, value: string, value2: string?)
	if type(value) ~= "string" then
		error("ApiFetchShowAgeVerificationOverlay thunk expects universeId to be a string")
	end

	value2 = value2 or ""
	if type(value2) ~= "string" then
		error("ApiFetchShowAgeVerificationOverlay thunk expects placeId to be a string")
	end

	return PerformFetch.Single(keyMapper(value), function(object) -- inferred equivalent call
		return GetShowAgeVerificationOverlay(p, value, value2):andThen(function(p)
			local responseBody = p.responseBody

			local isVoiceEnabled = false
			if responseBody.voiceSettings ~= nil then
				isVoiceEnabled = responseBody.voiceSettings.isVoiceEnabled
			end

			if responseBody.showAgeVerificationOverlay then
				mutedError(`showAgeVerificationOverlay is deprecated but was truthy for universe {value}`)
			end

			if
				responseBody ~= nil
				and responseBody.showAgeVerificationOverlay ~= nil
				and responseBody.universePlaceVoiceEnabledSettings ~= nil
			then
				local isPlaceEnabledForVoice = responseBody.universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
				local isUniverseEnabledForVoice = responseBody.universePlaceVoiceEnabledSettings.isUniverseEnabledForVoice
				local isUniverseEnabledForAvatarVideo = responseBody.universePlaceVoiceEnabledSettings.isUniverseEnabledForAvatarVideo

				object:dispatch(SetShowAgeVerificationOverlay(
					value,
					isPlaceEnabledForVoice,
					isUniverseEnabledForVoice,
					isVoiceEnabled,
					responseBody.showVoiceOptInOverlay,
					isUniverseEnabledForAvatarVideo,
					responseBody.elegibleToSeeVoiceUpsell
				))

				return Promise.resolve(p)
			end
			Logging.warn("Response from GetShowAgeVerificationOverlay is malformed!")
			return Promise.reject({ HttpError = Enum.HttpError.OK })
		end)
	end)
end

function ApiFetchShowAgeVerificationOverlay.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, keyMapper(p2)) -- inferred equivalent call
end

return ApiFetchShowAgeVerificationOverlay