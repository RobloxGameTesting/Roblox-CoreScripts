local ChallengeHeaders = require(script.Parent.ChallengeHeaders)
local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local constants = require(GenericChallenges.Utils.constants)
local ChallengeType = require(GenericChallenges.Types.ChallengeType)
local ChallengeParameters = require(GenericChallenges.Types.ChallengeParameters)
local TwoStepVerificationActionType = require(GenericChallenges.Types.TwoStepVerificationActionType)
local CaptchaActionType = require(GenericChallenges.Types.CaptchaActionType)
local parent = GenericChallenges.Parent

local base64 = require(parent.AuthCommon).Utils.Base64

local NotificationService = game:GetService("NotificationService")
local UserInputService = game:GetService("UserInputService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Cryo = require(parent.Cryo)

local function getUserDarkModeSettingQueryParam(): string -- 1 equivalent call inferred from this helper
	local isDark = string.lower(NotificationService.SelectedTheme) == "dark"
	return isDark and "true" or "false"
end

local function getUserAppTypeQueryParam()
	local platform = UserInputService:GetPlatform()
	local userAppTypeQueryParam = "unknown"
	if platform == Enum.Platform.Android then
		userAppTypeQueryParam = "android"
	elseif platform == Enum.Platform.IOS then
		userAppTypeQueryParam = "ios"
	elseif platform == Enum.Platform.Windows then
		userAppTypeQueryParam = "windows"
	elseif platform == Enum.Platform.OSX then
		userAppTypeQueryParam = "osx"
	elseif platform == Enum.Platform.UWP then
		userAppTypeQueryParam = "uwp"
	elseif platform == Enum.Platform.XBoxOne then
		userAppTypeQueryParam = "xbox"
	end
	return userAppTypeQueryParam
end

local function getChallengeTypeQueryParameters(p, data)
	if p == ChallengeType.Captcha then
		assert(data.actionType ~= nil, "actionType must be provided to render captcha")
		assert(data.dataExchangeBlob ~= nil, "dataExchangeBlob must be provided to render captcha")
		assert(data.captchaId ~= nil, "captchaId must be provided to render captcha")
		return {
			["action-type"] = CaptchaActionType.toRawValue(data.actionType),
			["data-exchange-blob"] = data.dataExchangeBlob,
			["captcha-id"] = data.captchaId,
		}
	elseif p == ChallengeType.TwoStepVerification then
		assert(data.challengeId ~= nil, "challengeId must be provided to render 2sv")
		assert(data.userId ~= nil, "userId must be provided to render 2sv")
		assert(data.actionType ~= nil, "actionType must be provided to render 2sv")
		assert(data.allowRememberDevice ~= nil, "allowRememberDevice must be provided to render 2sv")
		local state = {
			["challenge-id"] = data.challengeId,
			["user-id"] = data.userId,
			["action-type"] = TwoStepVerificationActionType.toRawValue(data.actionType),
			["allow-remember-device"] = data.allowRememberDevice and "true" or "false",
			["client-supports-2sv-recovery"] = data.clientSupports2svRecovery and "true" or "false",
		}
		if data.recoverySessionId ~= nil and string.len(data.recoverySessionId) > 0 then
			state["recovery-session-id"] = data.recoverySessionId
		end
		return state
	elseif p == ChallengeType.SecurityQuestions then
		assert(data.sessionId ~= nil, "sessionId must be provided to render security questions")
		assert(data.userId ~= nil, "userId must be provided to render security questions")
		return {
			["user-id"] = data.userId,
			["session-id"] = data.sessionId,
		}
	elseif p == ChallengeType.Reauthentication then
		return {}
	elseif p == ChallengeType.Generic then
		assert(data.genericChallengeId ~= nil, "genericChallengeId must be provided to render challenge")
		assert(data.genericChallengeType ~= nil, "genericChallengeType must be provided to render challenge")

		assert(data.genericChallengeMetadata ~= nil, "genericChallengeMetadata must be provided to render challenge")

		return {
			["generic-challenge-id"] = data.genericChallengeId,
			["generic-challenge-type"] = data.genericChallengeType,
			["challenge-metadata-json"] = data.genericChallengeMetadata,
		}
	end
	return {}
end

return function(data, p, data2)
	if data ~= nil then
		assert(data2 == nil, "challenge parameters cannot be specified for generic challenge rendering")
		assert(string.len(data.challengeId) > 0, "challenge id does not exist")
		assert(data.challengeType.typed ~= nil, "challenge is of an unknown type")
	end
	local generic = ChallengeType.Generic
	if p ~= nil then
		assert(ChallengeType.toRawValue(p) ~= nil, "challenge type is not valid")
		generic = p
	end

	local v = {
		[constants.appTypeQueryParam] = getUserAppTypeQueryParam(),
		[constants.challengeTypeQueryParam] = ChallengeType.toRawValue(generic),
		[constants.darkModeQueryParam] = getUserDarkModeSettingQueryParam(), -- inferred equivalent call
	}

	local challengeTypeQueryParameters

	if data2 ~= nil then
		challengeTypeQueryParameters = getChallengeTypeQueryParameters(generic, data2)
	else
		assert(data ~= nil, "challenge headers must be defined for generic challenge rendering")

		challengeTypeQueryParameters = {
			[constants.genericChallengeIdQueryParam] = data.challengeId,
			[constants.genericChallengeTypeQueryParam] = data.challengeType.raw,

			[constants.challengeMetadataJsonQueryParam] = base64.EncodeUrl(data.challengeMetadata.decoded),
		}
	end
	return UrlBuilder.new({
		base = UrlBase.WWW,
		path = "challenge/cdn/hybrid",
		query = Cryo.Dictionary.join(v, challengeTypeQueryParameters),
	})()
end