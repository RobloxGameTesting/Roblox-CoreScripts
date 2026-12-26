local HttpService = game:GetService("HttpService")
local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local default = require(parent.CrossExperienceVoice).CrossExperienceVoiceManager.default

local SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY = require(SquadsCore.Common.Constants).SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY
local SQUAD_VOICE_EU_MODAL_SEEN_KEY = require(SquadsCore.Common.Constants).SQUAD_VOICE_EU_MODAL_SEEN_KEY
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)
local setTableAppStorageKey = require(SquadsCore.Utils.appStorageAccess).setTableAppStorageKey

return function(callback, key: string, value, value2)
	return function(p)
		callback(p, {
			promptType = SquadPromptType.EuVoiceConsentPrompt,
			onConfirm = function()
				value[key] = true
				value2[key] = true
				setTableAppStorageKey(SQUAD_VOICE_EU_MODAL_SEEN_KEY, HttpService:JSONEncode(value))
				setTableAppStorageKey(
					SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY,
					HttpService:JSONEncode(value2)
				)
				default.default.VoiceEuModalConsented:Fire()
			end,
			onCancel = function()
				value[key] = true
				setTableAppStorageKey(SQUAD_VOICE_EU_MODAL_SEEN_KEY, HttpService:JSONEncode(value))
				default.default.VoiceEuModalRefused:Fire()
			end,
		})
	end
end