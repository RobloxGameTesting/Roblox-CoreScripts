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
local FFlagPasskeyRegistrationTimeoutGuard = require(AuthCommon.Flags.FFlagPasskeyRegistrationTimeoutGuard)

local PasskeyConstants = require(AuthCommon.Common.PasskeyConstants)

local function getStartPreauthRegistrationUrl(): string -- 1 equivalent call inferred from this helper
	return string.format("%sv1/passkey/start-preauth-registration", Url.AUTH_URL)
end

local function startPreauthPasskeyRegistration(callback, username: string?)
	local postBody = HttpService:JSONEncode({ username = username })

	return callback(getStartPreauthRegistrationUrl(), "POST", { postBody = postBody }):andThen(function(list) -- inferred equivalent call
		return Promise.resolve(list[1])
	end, function(value)
		local body = if type(value) == "table" then HttpService:JSONEncode(value) else nil

		return Promise.reject({
			body = body,
			name = PasskeyConstants.BACKEND_CREATION_ERROR_NAME,
			source = PasskeyConstants.START_STEP,
		})
	end)
end

local function attemptPreauthPasskeyRegistration(callback, username: string?)
	return startPreauthPasskeyRegistration(callback, username):andThen(function(p)
		local value = HttpService:JSONDecode(p.creationOptions)
		local timeout = tonumber(value.publicKey.timeout)
		value.keyType = PasskeyConstants.PLATFORM
		value.deviceBoundOnly = true

		local platform = UserInputService:GetPlatform()

		if platform ~= Enum.Platform.Android then
			value.publicKey.challenge = Base64.FromUrlSafeBase64(value.publicKey.challenge)
			value.publicKey.user.id = Base64.FromUrlSafeBase64(value.publicKey.user.id)
		end

		local json = HttpService:JSONEncode(value)
		return default:registerCredentials(
			default.CredentialsTypes.FIDO2,
			json,
			timeout / PasskeyConstants.PASSKEY_TIMEOUT_DURATION
		):andThen(function(json)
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

			local result = HttpService:JSONEncode(value)
			return Promise.resolve({ result = result, sessionId = p.sessionId })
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

return attemptPreauthPasskeyRegistration