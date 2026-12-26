local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local LoginRequests = require(AuthCommon.Http.Requests.LoginRequests)
local LoginResult = require(AuthCommon.Models.LoginResult)
local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)
local LoginMethods = require(AuthCommon.Enums.LoginMethods)
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local GetMultipleUsersPerCredentialErrorData = require(AuthCommon.Utils.GetMultipleUsersPerCredentialErrorData)
local GetLoginByCredentialSsoErrorMessage = require(AuthCommon.Utils.GetLoginByCredentialSsoErrorMessage)
local LoginByOtpSSOErrorsTelemetry = require(AuthCommon.Utils.LoginByOtpSSOErrorsTelemetry)

local GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin = require(parent.SharedFlags).GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin
local GetFFlagEnableLoginAccountSelector = require(parent.SharedFlags).GetFFlagEnableLoginAccountSelector
local FFlagEnableLastLoginMethodTracking = require(parent.SharedFlags).FFlagEnableLastLoginMethodTracking
local LoggingProtocol = require(parent.LoggingProtocol)
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies
local FFlagEnableEmailOtpSsoConnect = require(AuthCommon.Flags.FFlagEnableEmailOtpSsoConnect)

local defineFastFlag = game:DefineFastFlag("EnableIllegalChildAccountLinkingErrorMessageOnLoginByOtp", false)

local function loginRequest(p, p2, p3, p4, p5) -- 1 equivalent call inferred from this helper
	if FFlagEnableEmailOtpSsoConnect and getAppFeaturePolicies().getUseSingleSignOn() then
		return LoginRequests.singleSignOnConnectWithCredential(
			p,
			p2,
			p3,
			"EmailOtpSessionToken"
		)
	end
	return LoginRequests.logByOtp(p, p2, p3, p4, p5)
end

local function loginByOtp(p, p2, p3, securityQuestionsCallback, p4, p5)
	return function()
		local useSingleSignOn = FFlagEnableEmailOtpSsoConnect and getAppFeaturePolicies().getUseSingleSignOn()
		return loginRequest(p, p2, p3, p4, p5):andThen( -- inferred equivalent call
			function(list)
				assert(list, "no login attempt result")
				assert(#list == 1, "no result or more than one result")
				local loginResult = LoginResult.fromJsonData(list[1])
				assert(loginResult, "result invalid")
				if useSingleSignOn then
					local appFeaturePolicies = getAppFeaturePolicies()
					local flag = not appFeaturePolicies.getLinkedAuthEndpointsEnabled()
						or not appFeaturePolicies.getWebViewSupport()
					if flag and LoginResult.hasTwoStepData(loginResult) then
						return Promise.reject({
							errorCode = LoginErrorCodes.ServiceUnavailable,
							errorKey = "Authentication.Login.Response.Require2FAGeneric",
						})
					end
				end
				if FFlagEnableLastLoginMethodTracking then
					AppStorageUtilities.setLastSuccessfulSignInMethod(LoginMethods.EmailOtp)
				end
				return loginResult
			end,
			function(err)
				local decoded = HttpService:JSONDecode(err.Body)
				local errorKey
				local code = decoded.errors[1].code
				local securityQuestionsData
				local userFacingMessage = decoded
					and decoded.errors
					and decoded.errors[1]
					and decoded.errors[1].userFacingMessage

				if useSingleSignOn then
					warn("Login ErrorCode:", code)
					local message = GetLoginByCredentialSsoErrorMessage.getMessage(
						code,
						"Authentication.Login.Response.IncorrectOtpCode",
						"Authentication.Login.Response.UnknownErrorLoginWithDifferentMethod"
					)
					local msgShown = if type(message) == "table" then message[1] else message
					LoggingProtocol.default:logRobloxTelemetryEvent(LoginByOtpSSOErrorsTelemetry, nil, {
						ssoErrorCode = code,
						msgShown = msgShown,
					})
					return Promise.reject({
						errorKey = message,
						errorCode = GetLoginByCredentialSsoErrorMessage.getUiErrorCode(code),
						securityQuestionsCallback = securityQuestionsCallback,
						userFacingMessage = userFacingMessage,
					})
				end

				if code == LoginErrorCodes.IncorrectCValueOrPassword then
					errorKey = "Authentication.Login.Response.IncorrectOtpCode"
				elseif
					GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin()
					and code == LoginErrorCodes.SecurityQuestions
				then
					errorKey = "Authentication.Login.Response.SomethingWentWrong"
					if decoded.errors[1].fieldData then
						local httpServiceDecoded = HttpService:JSONDecode(decoded.errors[1].fieldData)
						if httpServiceDecoded.sessionId and httpServiceDecoded.userId then
							securityQuestionsData = httpServiceDecoded
							errorKey = nil
						end
					end
				else
					if GetFFlagEnableLoginAccountSelector() and code == LoginErrorCodes.MultipleUsersPerCredential then
						local multipleUsersPerCredentialErrorData = GetMultipleUsersPerCredentialErrorData(decoded)
						return Promise.reject({
							errorKey = errorKey,
							errorCode = code,
							usersData = multipleUsersPerCredentialErrorData,
						})
					end
					if code == LoginErrorCodes.ServiceUnavailable then
						errorKey = "Authentication.Login.Response.ServiceUnavailable"
					elseif defineFastFlag and code == LoginErrorCodes.IllegalChildAccountLinking then
						errorKey = "Authentication.Login.LinkIllegalChildAccountLinking"
					elseif code ~= LoginErrorCodes.AccountLocked then
						errorKey = "Authentication.Login.Response.UnknownErrorLoginWithDifferentMethod"
					end
				end
				return Promise.reject({
					errorKey = errorKey,
					errorCode = code,
					securityQuestionsData = securityQuestionsData,
					securityQuestionsCallback = securityQuestionsCallback,
					userFacingMessage = userFacingMessage,
				})
			end
		)
	end
end

return loginByOtp