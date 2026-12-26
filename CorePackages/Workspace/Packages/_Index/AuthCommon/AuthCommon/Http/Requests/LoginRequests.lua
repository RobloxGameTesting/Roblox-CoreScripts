local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)
local Http = require(parent.Http)
local Url = Http.Url
local getSingleSignOnUrls = require(AuthCommon.Utils.getSingleSignOnUrls)
local consoleAuthRequestWrapper = require(parent.Http).Utils.ConsoleAuthRequestWrapper
local HttpService = game:GetService("HttpService")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)

local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)

local GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin = require(parent.SharedFlags).GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin

local GetFFlagEnableLoginAccountSelector = require(parent.SharedFlags).GetFFlagEnableLoginAccountSelector
local FFlagEnableLuaAccountSwitch = require(parent.SharedFlags).FFlagEnableLuaAccountSwitch
local FFlagClearAccountBlobForPioneerLogin = require(AuthCommon.Flags.FFlagClearAccountBlobForPioneerLogin)
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch

local LoginRequests = {}

local function getLoginUrl(): string -- 6 equivalent calls inferred from this helper
	return string.format("%sv2/login", Url.AUTH_URL)
end

local function getAccountBlobForLogin() -- 6 equivalent calls inferred from this helper
	if FFlagClearAccountBlobForPioneerLogin and isPioneerLaunch() then
		AppStorageUtilities.setAccountBlob("")
		AppStorageUtilities.flush()
	end
	return FFlagEnableLuaAccountSwitch and AppStorageUtilities.getAccountBlob() or nil
end

function LoginRequests.logByPasskey(callback, value, password)
	local postBody = HttpService:JSONEncode({
		ctype = "Passkey",
		cvalue = HttpService:JSONEncode(value),
		password = password,
		accountBlob = getAccountBlobForLogin(), -- inferred equivalent call
	})
	return callback(getLoginUrl(), "POST", { postBody = postBody, maxRetryCount = 0 }) -- inferred equivalent call
end

function LoginRequests.logByUsername(callback, cvalue, password, data, p)
	local postBody = HttpService:JSONEncode({
		ctype = "Username",
		cvalue = cvalue,
		password = password,
		captchaToken = data and data.captchaToken or nil,
		captchaProvider = data and data.captchaProvider or nil,
		captchaId = data and data.captchaId or nil,
		securityQuestionSessionId = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.sessionId or nil,

		securityQuestionRedemptionToken = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.redemptionToken
			or nil,

		accountBlob = getAccountBlobForLogin(), -- inferred equivalent call
	})
	return callback(getLoginUrl(), "POST", { postBody = postBody, maxRetryCount = 0 }) -- inferred equivalent call
end

function LoginRequests.logByEmail(callback, cvalue, password, data, p, p2)
	local postBody = HttpService:JSONEncode({
		ctype = "Email",
		cvalue = cvalue,
		password = password,
		captchaToken = data and data.captchaToken or nil,
		captchaProvider = data and data.captchaProvider or nil,
		captchaId = data and data.captchaId or nil,
		securityQuestionSessionId = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.sessionId or nil,

		securityQuestionRedemptionToken = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.redemptionToken
			or nil,

		userId = GetFFlagEnableLoginAccountSelector() and p2 or nil,
		accountBlob = getAccountBlobForLogin(), -- inferred equivalent call
	})
	return callback(getLoginUrl(), "POST", { postBody = postBody, maxRetryCount = 0 }) -- inferred equivalent call
end

function LoginRequests.logByPhone(callback, cvalue, password, data, p, p2)
	local postBody = HttpService:JSONEncode({
		ctype = "PhoneNumber",
		cvalue = cvalue,
		password = password,
		captchaToken = data and data.captchaToken or nil,
		captchaProvider = data and data.captchaProvider or nil,
		captchaId = data and data.captchaId or nil,
		securityQuestionSessionId = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.sessionId or nil,

		securityQuestionRedemptionToken = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.redemptionToken
			or nil,

		userId = GetFFlagEnableLoginAccountSelector() and p2 or nil,
		accountBlob = getAccountBlobForLogin(), -- inferred equivalent call
	})
	return callback(getLoginUrl(), "POST", { postBody = postBody, maxRetryCount = 0 }) -- inferred equivalent call
end

function LoginRequests.loginWithCode(callback, cvalue, password, data, p)
	local postBody = HttpService:JSONEncode({
		ctype = "AuthToken",
		cvalue = cvalue,
		password = password,
		captchaToken = data and data.captchaToken or nil,
		captchaProvider = data and data.captchaProvider or nil,
		captchaId = data and data.captchaId or nil,
		securityQuestionSessionId = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.sessionId or nil,

		securityQuestionRedemptionToken = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.redemptionToken
			or nil,

		accountBlob = getAccountBlobForLogin(), -- inferred equivalent call
	})
	return callback(getLoginUrl(), "POST", { postBody = postBody, maxRetryCount = 0 }) -- inferred equivalent call
end

function LoginRequests.logByOtp(callback, cvalue, password, p, p2)
	local postBody = HttpService:JSONEncode({
		ctype = "EmailOtpSessionToken",
		cvalue = cvalue,
		password = password,
		securityQuestionSessionId = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.sessionId or nil,

		securityQuestionRedemptionToken = GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin() and p and p.redemptionToken
			or nil,

		userId = GetFFlagEnableLoginAccountSelector() and p2 or nil,
		accountBlob = getAccountBlobForLogin(), -- inferred equivalent call
	})
	return callback(getLoginUrl(), "POST", { postBody = postBody, maxRetryCount = 0 }) -- inferred equivalent call
end

function LoginRequests.singleSignOnLogin(p)
	local singleSignOnUrls = getSingleSignOnUrls()
	local login = singleSignOnUrls.login
	if login then
		local login2 = login()
		local postBody
		if singleSignOnUrls.linkingPlatform then
			postBody = HttpService:JSONEncode({
				identityProvider = singleSignOnUrls.linkingPlatform,
			})
		else
			postBody = "{}"
		end

		return consoleAuthRequestWrapper(
			p,
			login2,
			"POST",
			{ postBody = postBody, maxRetryCount = 0 },
			true
		)
	end
	return Promise.reject({ errorCode = LoginErrorCodes.ServiceUnavailable })
end

function LoginRequests.singleSignOnConnectWithCode(p, cvalue, password)
	local singleSignOnUrls = getSingleSignOnUrls()
	local connect = singleSignOnUrls.connect
	local postBody = HttpService:JSONEncode({
		ctype = "AuthToken",
		cvalue = cvalue,
		password = password,
		accountLinkParameters =
			if singleSignOnUrls.linkingPlatform then {
				LinkingPlatform = singleSignOnUrls.linkingPlatform,
			} else nil,
	})

	if connect then
		local result = connect()
		return consoleAuthRequestWrapper(p, result, "POST", { postBody = postBody, maxRetryCount = 0 })
	end
	return Promise.reject({ errorCode = LoginErrorCodes.ServiceUnavailable })
end

function LoginRequests.singleSignOnConnectWithCredential(p, cvalue, password, ctype)
	local singleSignOnUrls = getSingleSignOnUrls()
	local connect = singleSignOnUrls.connect
	local postBody = HttpService:JSONEncode({
		ctype = ctype,
		cvalue = cvalue,
		password = password,
		accountLinkParameters =
			if singleSignOnUrls.linkingPlatform then {
				LinkingPlatform = singleSignOnUrls.linkingPlatform,
			} else nil,
	})

	if connect then
		local result = connect()
		return consoleAuthRequestWrapper(p, result, "POST", { postBody = postBody, maxRetryCount = 0 })
	end
	return Promise.reject({ errorCode = LoginErrorCodes.ServiceUnavailable })
end

return LoginRequests