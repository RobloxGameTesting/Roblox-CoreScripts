local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local AuthCommon = script:FindFirstAncestor("AuthCommon")

local parent = AuthCommon.Parent
local Base64 = require(AuthCommon.Utils.Base64)
local Promise = require(parent.Promise)
local Http = require(parent.Http)
local Url = Http.Url
local CredentialsProtocol = require(parent.CredentialsProtocol)
local default = CredentialsProtocol.CredentialsProtocol.default
local Logger = require(parent.Loggers).Logger
local PasskeyConstants = require(AuthCommon.Common.PasskeyConstants)
local SharedFlags = require(parent.SharedFlags)
local FFlagEmitPasskeyRegistrationSourceOnFinish = SharedFlags.FFlagEmitPasskeyRegistrationSourceOnFinish
local FFlagPasskeyRegistrationTimeoutGuard = require(AuthCommon.Flags.FFlagPasskeyRegistrationTimeoutGuard)

local function getFinishRegistrationUrl(): string -- 1 equivalent call inferred from this helper
	return string.format("%sv1/passkey/FinishRegistration", Url.AUTH_URL)
end

local function finishPasskeyRegistration(callback, postBody: string)
	return callback(getFinishRegistrationUrl(), "POST", { postBody = postBody }):andThen(function(p) -- inferred equivalent call
		return Promise.resolve(p)
	end, function(value)
		local body = if type(value) == "table" then HttpService:JSONEncode(value) else nil

		return Promise.reject({
			body = body,
			name = PasskeyConstants.BACKEND_CREATION_ERROR_NAME,
			source = PasskeyConstants.FINISH_STEP,
		})
	end)
end

local function getStartRegistrationUrl(p: string?): string -- 1 equivalent call inferred from this helper
	local text = string.format("%sv1/passkey/StartRegistration", Url.AUTH_URL)
	if p then
		return string.format("%s?flow=%s", text, p)
	end
	return text
end

local function startPasskeyRegistration(callback, p: string?, isSilentUpgrade: boolean?)
	local v = {
		postBody = HttpService:JSONEncode({ isSilentUpgrade = isSilentUpgrade }),
	}

	return callback(getStartRegistrationUrl(p), "POST", v, isSilentUpgrade):andThen( -- inferred equivalent call
		function(list)
			return Promise.resolve(list[1])
		end,
		function(value)
			local body = if type(value) == "table" then HttpService:JSONEncode(value) else nil

			return Promise.reject({
				body = body,
				name = PasskeyConstants.BACKEND_CREATION_ERROR_NAME,
				source = PasskeyConstants.START_STEP,
			})
		end
	)
end

local function attemptPasskeyRegistration(callback, p: string?, isSilentPasskeyUpgrade: boolean?, p2: string?)
	return startPasskeyRegistration(callback, p, isSilentPasskeyUpgrade):andThen(function(p)
		local value = HttpService:JSONDecode(p.creationOptions)
		local sessionId = p.sessionId
		local timeout = tonumber(value.publicKey.timeout)
		value.keyType = "platform"
		value.deviceBoundOnly = true
		value.isSilentPasskeyUpgrade = isSilentPasskeyUpgrade

		local platform = UserInputService:GetPlatform()

		if platform ~= Enum.Platform.Android then
			value.publicKey.challenge = Base64.FromUrlSafeBase64(value.publicKey.challenge)
			value.publicKey.user.id = Base64.FromUrlSafeBase64(value.publicKey.user.id)
		end

		local json = HttpService:JSONEncode(value)

		return default:registerCredentials(default.CredentialsTypes.FIDO2, json, timeout / 1000)
			:andThen(function(json)
				if FFlagPasskeyRegistrationTimeoutGuard and json == nil then
					return Promise.reject({
						body = "Null result",
						name = PasskeyConstants.USER_OS_DIALOG_ERROR_NAME,
						source = PasskeyConstants.CREDENTIALS_PROTOCOL_REGISTER_CREDENTIALS_EMPTY_RESPONSE,
					})
				end
				local value = HttpService:JSONDecode(json)
				if value == nil or next(value) == nil then
					return Promise.reject({
						body = "Null resultTable",
						name = PasskeyConstants.USER_OS_DIALOG_ERROR_NAME,
						source = PasskeyConstants.CREDENTIALS_PROTOCOL_REGISTER_CREDENTIALS_EMPTY_RESPONSE,
					})
				end
				if value.errorCode ~= nil then
					Logger:warning(
						"Passkey credential signing failed. Error {} ({}) returned.",
						value.errorCode,
						value.errorMsg
					)
					return Promise.reject({
						body = value.errorMsg,
						name = PasskeyConstants.USER_OS_DIALOG_ERROR_NAME,
						source = PasskeyConstants.CREDENTIALS_PROTOCOL_REGISTER_CREDENTIALS_ERROR_CODE,
					})
				end
				value.id = Base64.ToUrlSafeBase64(value.id)
				value.rawId = Base64.ToUrlSafeBase64(value.rawId)
				value.response.attestationObject = Base64.ToUrlSafeBase64(value.response.attestationObject)
				value.response.clientDataJSON = Base64.ToUrlSafeBase64(value.response.clientDataJSON)

				local value2 = {
					sessionId = sessionId,
					credentialNickname = "Passkey",
					attestationResponse = HttpService:JSONEncode(value),

					source = if FFlagEmitPasskeyRegistrationSourceOnFinish then p2 else nil,
				}
				local postBody = HttpService:JSONEncode(value2)
				return finishPasskeyRegistration(callback, postBody)
			end, function(body)
				return Promise.reject({
					body = body,
					name = PasskeyConstants.USER_OS_DIALOG_ERROR_NAME,
					source = PasskeyConstants.CREDENTIALS_PROTOCOL_REGISTER_CREDENTIALS_OTHER_ERR,
				})
			end)
	end, function(body)
		if type(body) == "table" and body.name then
			return Promise.reject(body)
		end
		return Promise.reject({
			body = body,
			name = PasskeyConstants.BACKEND_CREATION_ERROR_NAME,
			source = PasskeyConstants.UNKNOWN_BACKEND_ERROR,
		})
	end)
end

return attemptPasskeyRegistration