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
local LoggingProtocol = require(parent.LoggingProtocol)
local LoginByUsernameSSOErrorsTelemetry = require(AuthCommon.Utils.LoginByUsernameSSOErrorsTelemetry)
local GetLoginByUsernameErrorMessage = require(AuthCommon.Utils.GetLoginByUsernameErrorMessage)
local LoginMethods = require(AuthCommon.Enums.LoginMethods)
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local recordLogin = require(AuthCommon.Utils.recordLogin)

local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies

local GetDxBlob = require(AuthCommon.Utils.GetDxBlob)
local GetCaptchaDataJson = require(AuthCommon.Utils.GetCaptchaDataJson)

local GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin = require(parent.SharedFlags).GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin
local FFlagEnableLastLoginMethodTracking = require(parent.SharedFlags).FFlagEnableLastLoginMethodTracking
local FFlagEnableRecordLogin = require(parent.SharedFlags).FFlagEnableRecordLogin

local defineFastFlag = game:DefineFastFlag("EnableIllegalChildAccountLinkingErrorMessageOnLoginByCode", false)
local FFlagEnableQuickLoginNetworkChangedError = require(AuthCommon.Flags.FFlagEnableQuickLoginNetworkChangedError)

local function loginRequest(p, cvalue, p2, p3, p4) -- 1 equivalent call inferred from this helper
	local useSingleSignOn = getAppFeaturePolicies().getUseSingleSignOn()
	if useSingleSignOn then
		return LoginRequests.singleSignOnConnectWithCode(p, cvalue, p2)
	end
	return LoginRequests.loginWithCode(p, cvalue, p2, p3, p4)
end

local function loginByCode(p, cvalue, p2, captchaCallback, p3, securityQuestionsCallback, p4)
	return function(object)
		local useSingleSignOn = getAppFeaturePolicies().getUseSingleSignOn()
		return loginRequest(p, cvalue, p2, p3, p4):andThen( -- inferred equivalent call
			function(list)
				assert(list, "no login attempt result")
				assert(#list == 1, "no result or more than one result")
				assert(LoginResult.fromJsonData(list[1]), "result invalid")
				if FFlagEnableLastLoginMethodTracking then
					AppStorageUtilities.setLastSuccessfulSignInMethod(LoginMethods.QuickLogin)
				end
				local loginResult = LoginResult.fromJsonData(list[1])
				if FFlagEnableRecordLogin then
					pcall(function()
						recordLogin(loginResult, LoginMethods.QuickLogin, loginResult.user.name)
					end)
				end
				return loginResult
			end,
			function(err)
				local decoded = HttpService:JSONDecode(err.Body)
				local code = decoded and decoded.errors and decoded.errors[1] and decoded.errors[1].code
				local securityQuestionsData
				local login
				local userFacingMessage = decoded
					and decoded.errors
					and decoded.errors[1]
					and decoded.errors[1].userFacingMessage

				if code == LoginErrorCodes.Captcha then
					GetDxBlob(decoded)

					local captchaDataJson, dxBlob = GetCaptchaDataJson(decoded)
					local v = {
						name = AppPage.CaptchaNative,
						detail = "",
						extraProps = {
							captchaCallback = captchaCallback,
							captchaType = "login",
							cvalueType = "authToken",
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
					login = "Authentication.Login.Response.SomethingWentWrong"
					if decoded.errors[1].fieldData then
						local httpServiceDecoded = HttpService:JSONDecode(decoded.errors[1].fieldData)
						if httpServiceDecoded.sessionId and httpServiceDecoded.userId then
							securityQuestionsData = httpServiceDecoded
							login = nil
						end
					end
				elseif defineFastFlag and code == LoginErrorCodes.IllegalChildAccountLinking then
					login = "Authentication.Login.LinkIllegalChildAccountLinking"
				elseif FFlagEnableQuickLoginNetworkChangedError and code == LoginErrorCodes.NetworkChanged then
					login = "Authentication.CrossDevice.Label.InvalidLocationError"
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
			end
		)
	end
end

return loginByCode