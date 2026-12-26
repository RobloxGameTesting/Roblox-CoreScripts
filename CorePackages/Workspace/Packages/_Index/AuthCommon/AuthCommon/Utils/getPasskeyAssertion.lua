local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Base64 = require(AuthCommon.Utils.Base64)
local CredentialsProtocol = require(parent.CredentialsProtocol)
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)

local CredentialsProtocolErrorCodes = CredentialsProtocol.CredentialsProtocolErrorCodes

local CREDENTIALSPROTOCOL_GETCREDENTIALS_DEFAULTTIMEOUT = CredentialsProtocol.Constants.Defaults.CREDENTIALSPROTOCOL_GETCREDENTIALS_DEFAULTTIMEOUT

local function parseCredentialsResult(sessionId: string, json: string?)
	if json == nil then
		return { status = "noCredential" }
	end
	local credential = HttpService:JSONDecode(json)
	if credential == nil or next(credential) == nil then
		return { status = "noCredential" }
	end
	if credential.errorCode ~= nil then
		local errorName = CredentialsProtocolErrorCodes.GetCredentialsErrorCodes[tonumber(credential.errorCode) or -1]
			or string.format(CredentialsProtocolErrorCodes.UNMAPPED_ERROR_CODE, tostring(credential.errorCode))
		return {
			status = "credentialError",
			errorCode = tostring(credential.errorCode),
			errorMsg = if type(credential.errorMsg) == "string" then credential.errorMsg else nil,
			errorName = errorName,
			cancelled = errorName == "CANCELLATION_ERROR",
		}
	end

	credential.id = Base64.ToUrlSafeBase64(credential.id)
	credential.rawId = Base64.ToUrlSafeBase64(credential.rawId)
	credential.response.signature = Base64.ToUrlSafeBase64(credential.response.signature)

	if credential.response.userHandle ~= nil then
		credential.response.userHandle = Base64.ToUrlSafeBase64(credential.response.userHandle)
	end
	credential.response.authenticatorData = Base64.ToUrlSafeBase64(credential.response.authenticatorData)
	credential.response.clientDataJSON = Base64.ToUrlSafeBase64(credential.response.clientDataJSON)

	return { status = "asserted", sessionId = sessionId, credential = credential }
end

return function(data)
	local credentialsProtocol = data.credentialsProtocol or CredentialsProtocol.CredentialsProtocol.default
	local platform = data.platform or UserInputService:GetPlatform()

	return Promise.new(function(resolve)
		local function settle(p) -- 6 equivalent calls inferred from this helper
			resolve(p)
		end

		local success, result, v = pcall(function()
			return data.startAuthentication():await()
		end)
		if not success then
			settle({ status = "startFailed" }) -- inferred equivalent call
		elseif result then
			local sessionId = if typeof(v) == "table" then v.sessionId else nil
			if typeof(sessionId) ~= "string" or sessionId == "" then
				settle({ status = "startFailed" }) -- inferred equivalent call
			else
				local success2, result2 = pcall(function()
					local value = HttpService:JSONDecode(v.authenticationOptions)
					local timeout = tonumber(value.publicKey.timeout)
					local v2 = if timeout then timeout / 1000 else CREDENTIALSPROTOCOL_GETCREDENTIALS_DEFAULTTIMEOUT
					value.keyType = "platform"
					value.deviceBoundOnly = data.deviceBoundOnly

					if platform ~= Enum.Platform.Android then
						local publicKey = value.publicKey
						publicKey.challenge = Base64.FromUrlSafeBase64(publicKey.challenge)
						if publicKey.allowCredentials then
							for _, allowCredential in ipairs(publicKey.allowCredentials) do
								allowCredential.id = Base64.FromUrlSafeBase64(allowCredential.id)
							end
						end
					end

					local success, err = credentialsProtocol:getCredentials(
						credentialsProtocol.CredentialsTypes.FIDO2,
						HttpService:JSONEncode(value),
						v2
					)
						:await()
					if success then
						settle(parseCredentialsResult(sessionId, err)) -- inferred equivalent call
					else
						settle({ status = "failed", error = err }) -- inferred equivalent call
					end
				end)
				if not success2 then
					settle({ status = "failed", error = result2 }) -- inferred equivalent call
				end
			end
		else
			local errorCode = if typeof(v) == "table" then v.errorCode else nil

			settle({ status = "startFailed", errorCode = errorCode }) -- inferred equivalent call
		end
	end)
end