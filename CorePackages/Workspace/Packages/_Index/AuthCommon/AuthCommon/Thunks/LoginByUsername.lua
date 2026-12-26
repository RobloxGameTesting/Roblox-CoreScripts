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
local LoginByUsernameSSOErrorsTelemetry = require(AuthCommon.Utils.LoginByUsernameSSOErrorsTelemetry)
local GetLoginByUsernameErrorMessage = require(AuthCommon.Utils.GetLoginByUsernameErrorMessage)
local LoginMethods = require(AuthCommon.Enums.LoginMethods)
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local recordLogin = require(AuthCommon.Utils.recordLogin)

local LoggingProtocol = require(parent.LoggingProtocol)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local GetDxBlob = require(AuthCommon.Utils.GetDxBlob)
local GetCaptchaDataJson = require(AuthCommon.Utils.GetCaptchaDataJson)

local GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin = require(parent.SharedFlags).GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin
local FFlagEnableLastLoginMethodTracking = require(parent.SharedFlags).FFlagEnableLastLoginMethodTracking
local defineFastFlag = game:DefineFastFlag("EnablePasskeyOnlyUserErrorMessage", false)
local FFlagEnableRecordLogin = require(parent.SharedFlags).FFlagEnableRecordLogin

local defineFastFlag2 = game:DefineFastFlag("EnableIllegalChildAccountLinkingErrorMessageOnLoginByUsername", false)
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast

local function loginRequest(p, cvalue, p2, p3, p4) -- 1 equivalent call inferred from this helper
	local useSingleSignOn = getAppFeaturePolicies().getUseSingleSignOn()
	if useSingleSignOn then
		return LoginRequests.singleSignOnConnectWithCredential(p, cvalue, p2, "Username")
	end
	return LoginRequests.logByUsername(p, cvalue, p2, p3, p4)
end

local function loginByUsername(p, cvalue, p2, captchaCallback, p3, securityQuestionsCallback, p4)
	return function(object)
		local useSingleSignOn = getAppFeaturePolicies().getUseSingleSignOn()
		return loginRequest(p, cvalue, p2, p3, p4):andThen(function(list) -- inferred equivalent call
			assert(list, "no login attempt result")
			assert(#list == 1, "no result or more than one result")
			local loginResult = LoginResult.fromJsonData(list[1])
			assert(loginResult, "result invalid")
			local appFeaturePolicies = getAppFeaturePolicies()

			local v = useSingleSignOn and not appFeaturePolicies.getLinkedAuthEndpointsEnabled()
				or not appFeaturePolicies.getWebViewSupport()

			if v and loginResult and LoginResult.hasTwoStepData(loginResult) then
				return Promise.reject({
					errorCode = LoginErrorCodes.ServiceUnavailable,
					errorKey = "Authentication.Login.Response.Require2FAGeneric",
				})
			end

			if FFlagEnableLastLoginMethodTracking then
				AppStorageUtilities.setLastSuccessfulSignInMethod(LoginMethods.Username)
			end

			if FFlagEnableRecordLogin then
				pcall(function()
					recordLogin(loginResult, LoginMethods.Username, cvalue)
				end)
			end

			return loginResult
		end, function(networkingErrorToast)
			if
				networkingErrorToast.Body == nil
				and networkingErrorToast.HttpError ~= nil
				and networkingErrorToast.HttpError ~= Enum.HttpError.OK
			then
				object:dispatch(setNetworkingErrorToast(networkingErrorToast))
				return Promise.reject({ errorKey = nil, errorCode = nil })
			end

			local decoded = HttpService:JSONDecode(networkingErrorToast.Body)
			local login
			local code = decoded.errors[1].code
			local securityQuestionsData
			local userFacingMessage = decoded
				and decoded.errors
				and decoded.errors[1]
				and decoded.errors[1].userFacingMessage

			if code == LoginErrorCodes.IncorrectCValueOrPassword then
				login = "Authentication.Login.Response.IncorrectUsernamePassword"
			elseif code == LoginErrorCodes.Captcha then
				GetDxBlob(decoded)

				local captchaDataJson, dxBlob = GetCaptchaDataJson(decoded)

				local v = {
					name = AppPage.CaptchaNative,
					detail = "",
					extraProps = {
						captchaCallback = captchaCallback,
						captchaType = "login",
						captchaId = captchaDataJson,
						cvalueType = "username",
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
			elseif GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and code == LoginErrorCodes.SecurityQuestions then
				login = "Authentication.Login.Response.SomethingWentWrong"
				if decoded.errors[1].fieldData then
					local httpServiceDecoded = HttpService:JSONDecode(decoded.errors[1].fieldData)
					if httpServiceDecoded.sessionId and httpServiceDecoded.userId then
						securityQuestionsData = httpServiceDecoded
						login = nil
					end
				end
			elseif code == LoginErrorCodes.ServiceUnavailable then
				login = "Authentication.Login.Response.ServiceUnavailable"
			elseif defineFastFlag2 and code == LoginErrorCodes.IllegalChildAccountLinking then
				login = "Authentication.Login.LinkIllegalChildAccountLinking"
			elseif defineFastFlag and code == LoginErrorCodes.PasskeyOnlyUser then
				login = "Authentication.Login.Error.PasskeyOnlyAccount"
			elseif code ~= LoginErrorCodes.AccountLocked then
				login = "Authentication.Login.Response.SomethingWentWrong"
			end

			if useSingleSignOn then
				warn("Login ErrorCode:", code)
				login = GetLoginByUsernameErrorMessage(code)

				local msgShown = if type(login) == "table" then login[1] else login
				local default = LoggingProtocol.default
				default:logRobloxTelemetryEvent(LoginByUsernameSSOErrorsTelemetry, nil, {
					ssoErrorCode = code,
					msgShown = msgShown,
				})
			end

			return Promise.reject({
				errorKey = login,
				errorCode = code,
				securityQuestionsData = securityQuestionsData,
				securityQuestionsCallback = securityQuestionsCallback,
				userFacingMessage = userFacingMessage,
			})
		end)
	end
end

return loginByUsername