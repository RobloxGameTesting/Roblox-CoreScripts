local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local LoginRequests = require(AuthCommon.Http.Requests.LoginRequests)
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local LoginResult = require(AuthCommon.Models.LoginResult)
local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)
local LoginMethods = require(AuthCommon.Enums.LoginMethods)
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local GetMultipleUsersPerCredentialErrorData = require(AuthCommon.Utils.GetMultipleUsersPerCredentialErrorData)

local GetDxBlob = require(AuthCommon.Utils.GetDxBlob)
local GetCaptchaDataJson = require(AuthCommon.Utils.GetCaptchaDataJson)
local GetLoginByCredentialSsoErrorMessage = require(AuthCommon.Utils.GetLoginByCredentialSsoErrorMessage)
local LoginByEmailSSOErrorsTelemetry = require(AuthCommon.Utils.LoginByEmailSSOErrorsTelemetry)

local GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin = require(parent.SharedFlags).GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin
local GetFFlagEnableLoginAccountSelector = require(parent.SharedFlags).GetFFlagEnableLoginAccountSelector
local FFlagEnableLastLoginMethodTracking = require(parent.SharedFlags).FFlagEnableLastLoginMethodTracking
local recordLogin = require(AuthCommon.Utils.recordLogin)
local FFlagEnableRecordLogin = require(parent.SharedFlags).FFlagEnableRecordLogin
local LoggingProtocol = require(parent.LoggingProtocol)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local defineFastFlag = game:DefineFastFlag("EnableIllegalChildAccountLinkingErrorMessageOnLoginByEmail", false)
local FFlagEnableEmailSsoConnect = require(AuthCommon.Flags.FFlagEnableEmailSsoConnect)

local function loginRequest(p, cvalue, p2, p3, p4, p5)
	if FFlagEnableEmailSsoConnect and getAppFeaturePolicies().getUseSingleSignOn() then
		return LoginRequests.singleSignOnConnectWithCredential(p, cvalue, p2, "Email")
	end
	return LoginRequests.logByEmail(
		p,
		cvalue,
		p2,
		p3,
		p4,
		p5
	)
end

local function loginByEmail(p, cvalue, p2, captchaCallback, p3, securityQuestionsCallback, p4, p5, flag: boolean?)
	return function(object)
		local useSingleSignOn = FFlagEnableEmailSsoConnect and getAppFeaturePolicies().getUseSingleSignOn()
		return loginRequest(p, cvalue, p2, p3, p4, p5):andThen(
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
					AppStorageUtilities.setLastSuccessfulSignInMethod(LoginMethods.Email)
				end
				if FFlagEnableRecordLogin then
					pcall(function()
						recordLogin(loginResult, LoginMethods.Email, cvalue)
					end)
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
						"Authentication.Login.Response.IncorrectEmailOrPassword",
						"Authentication.Login.Response.UnverifiedEmailLoginWithUsername"
					)
					local msgShown = if type(message) == "table" then message[1] else message
					LoggingProtocol.default:logRobloxTelemetryEvent(LoginByEmailSSOErrorsTelemetry, nil, {
						ssoErrorCode = code,
						msgShown = msgShown,
					})
					local state = {
						errorKey = message,
						errorCode = GetLoginByCredentialSsoErrorMessage.getUiErrorCode(code),
						securityQuestionsCallback = securityQuestionsCallback,
						userFacingMessage = userFacingMessage,
					}
					if flag and GetLoginByCredentialSsoErrorMessage.isMultipleAccountsError(code) then
						state.errorCode = code
						state.usersData = GetMultipleUsersPerCredentialErrorData(decoded)
					end
					return Promise.reject(state)
				end

				if code == LoginErrorCodes.IncorrectCValueOrPassword then
					errorKey = "Authentication.Login.Response.IncorrectEmailOrPassword"
				elseif code == LoginErrorCodes.Captcha then
					GetDxBlob(decoded)

					local captchaDataJson, dxBlob = GetCaptchaDataJson(decoded)

					local v = {
						name = AppPage.CaptchaNative,
						detail = "",
						extraProps = {
							captchaCallback = captchaCallback,
							captchaType = "login",
							cvalueType = "email",
							captchaId = captchaDataJson,
							cvalue = cvalue,
							dxBlob = dxBlob,
							backNavigationDisabledWhileLoading = true,
						},
					}
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.down(navigationCommands.fromLegacyPage(v))
					else
						object:dispatch(navigateDown(v))
					end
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
					if code == LoginErrorCodes.MoreThanOneUsername then
						errorKey = "Authentication.Login.Response.MoreThanOneUsername"
					elseif code == LoginErrorCodes.ServiceUnavailable then
						errorKey = "Authentication.Login.Response.ServiceUnavailable"
					elseif code == LoginErrorCodes.AccountNotVerified then
						errorKey = "Authentication.Login.Response.UnverifiedEmailLoginWithUsername"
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

return loginByEmail