local HttpService = game:GetService("HttpService")
local AuthCommon = script:FindFirstAncestor("AuthCommon")

local parent = AuthCommon.Parent
local Base64 = require(AuthCommon.Utils.Base64)
local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local PasskeyConstants = require(AuthCommon.Common.PasskeyConstants)

local FFlagEmitPasskeyRegistrationSourceOnFinish = require(parent.SharedFlags).FFlagEmitPasskeyRegistrationSourceOnFinish

local function getFinishRegistrationUrl(): string -- 1 equivalent call inferred from this helper
	return string.format("%sv1/passkey/finish-ar-preauth-registration", Url.AUTH_URL)
end

local function finishARPreauthPasskeyRegistration(callback, postBody)
	return callback(getFinishRegistrationUrl(), "POST", { postBody = postBody }):andThen(function(p) -- inferred equivalent call
		return Promise.resolve(p)
	end, function(value)
		local body = if type(value) == "table" then HttpService:JSONEncode(value) else nil
		return Promise.reject({ body = body, name = PasskeyConstants.BACKEND_CREATION_ERROR_NAME })
	end)
end

local function attemptFinishARPreauthPasskeyRegistration(
	callback,
	recoverySession,
	passkeySessionId,
	userId,
	json,
	isPostRecovery,
	p
)
	local value = HttpService:JSONDecode(json)
	value.id = Base64.ToUrlSafeBase64(value.id)
	value.rawId = Base64.ToUrlSafeBase64(value.rawId)
	value.response.attestationObject = Base64.ToUrlSafeBase64(value.response.attestationObject)
	value.response.clientDataJSON = Base64.ToUrlSafeBase64(value.response.clientDataJSON)

	local value2 = {
		recoverySession = recoverySession,
		passkeySessionId = passkeySessionId,
		passkeyRegistrationResponse = HttpService:JSONEncode(value),

		userId = userId,
		isPostRecovery = isPostRecovery,
		source = if FFlagEmitPasskeyRegistrationSourceOnFinish then p else nil,
	}
	local postBody = HttpService:JSONEncode(value2)
	return finishARPreauthPasskeyRegistration(callback, postBody)
end

return attemptFinishARPreauthPasskeyRegistration