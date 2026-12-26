local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)

local Http = require(parent.Http)
local Url = require(parent.Http).Url

local AuthCommon = require(parent.AuthCommon)
local getSingleSignOnUrls = AuthCommon.Utils.getSingleSignOnUrls
local AppStorageUtilities = AuthCommon.Utils.AppStorageUtilities

local consoleAuthRequestWrapper = require(parent.Http).Utils.ConsoleAuthRequestWrapper

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableLuaAccountSwitch = SharedFlags.FFlagEnableLuaAccountSwitch
local FFlagEnableKoreaKISACompliance = SharedFlags.FFlagEnableKoreaKISACompliance
local GetFFlagEnableAuditForSinglePageSignUp = SharedFlags.GetFFlagEnableAuditForSinglePageSignUp
local GetFFlagEnableAuditForSso = SharedFlags.GetFFlagEnableAuditForSso

local SignUpV2ErrorCodes = require(AuthSignup.Enums.SignUpV2ErrorCodes)

local t = require(parent.t)

local SignUpRequests = {}

function SignUpRequests.signUp(callback, username, password, birthdate, bundleId, data)
	assert(type(username) == "string", "invalid username has been passed into SignUpRequests.signUp")
	assert(type(password) == "string", "invalid password has been passed into SignUpRequests.signUp")
	assert(type(birthdate) == "string", "invalid birthdate has been passed into SignUpRequests.signUp")
	assert(
		tonumber(bundleId) and type(bundleId) == "string",
		"invalid bundleId has been passed into SignUpRequests.signUp"
	)

	local text = string.format("%sv3/signup", Url.AUTH_URL)

	local postBody = HttpService:JSONEncode({
		username = username,
		password = password,
		birthdate = birthdate,
		bundleId = bundleId,
		captchaId = data and data.captchaId or nil,
		captchaToken = data and data.captchaToken or nil,
		captchaProvider = data and data.captchaProvider or nil,
		accountBlob = FFlagEnableLuaAccountSwitch and AppStorageUtilities.getAccountBlob() or nil,
	})

	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end

local interface = t.interface({
	username = t.string,
	password = t.string,
	gender = t.string,
	birthday = t.string,
	displayName = t.optional(t.string),
	locale = t.optional(t.string),
	email = t.optional(t.string),
})

local interface2 = t.interface({
	username = t.string,
	isExpressSignup = t.literal(true),
})

local union = t.union(interface, interface2)

function SignUpRequests.signUpV2(callback, data, data2)
	assert(union(data))

	local captchaId = data2 and data2.captchaId or nil
	local captchaToken = data2 and data2.captchaToken or nil
	local captchaProvider = data2 and data2.captchaProvider or nil

	local text = string.format("%sv2/signup", Url.AUTH_URL)

	local postBody = HttpService:JSONEncode({
		username = data.username,
		password = data.password,
		gender = data.gender,
		birthday = data.birthday,
		locale = data.locale,
		email = data.email,
		otpSession = if FFlagEnableKoreaKISACompliance then data.otpSession else nil,
		agreementIds = data.agreementIds,
		displayName = data.displayName,
		isTosAgreementBoxChecked = true,
		captchaId = captchaId,
		captchaToken = captchaToken,
		captchaProvider = captchaProvider,
		accountBlob = FFlagEnableLuaAccountSwitch and AppStorageUtilities.getAccountBlob() or nil,
		passkeySessionId = data.passkeySessionId,
		passkeyRegistrationResponse = data.passkeyRegistrationResponse,
		isExpressSignup = data.isExpressSignup,
		auditSystemContent = if GetFFlagEnableAuditForSinglePageSignUp() and data.capturedAuditContent and next(data.capturedAuditContent) ~= nil
			then {
				capturedAuditContent = data.capturedAuditContent,
				additionalAuditContent = data.additionalAuditContent,
			}
			else nil,
	})

	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end

local interface3 = t.interface({
	username = t.string,
	password = t.string,
	gender = t.string,
	birthday = t.string,
	verifiedSignupVoucher = t.string,
})

function SignUpRequests.verifiedSignup(callback, data, data2)
	assert(interface3(data))

	local captchaId = data2 and data2.captchaId or nil
	local captchaToken = data2 and data2.captchaToken or nil
	local captchaProvider = data2 and data2.captchaProvider or nil

	local text = string.format("%sv1/verified-signup", Url.AUTH_URL)
	local postBody = HttpService:JSONEncode({
		username = data.username,
		password = data.password,
		gender = data.gender,
		birthday = data.birthday,
		voucher = data.verifiedSignupVoucher,
		agreementIds = data.agreementIds,
		isTosAgreementBoxChecked = true,
		captchaId = captchaId,
		captchaToken = captchaToken,
		captchaProvider = captchaProvider,
		accountBlob = FFlagEnableLuaAccountSwitch and AppStorageUtilities.getAccountBlob() or nil,
	})

	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end

function SignUpRequests.singleSignOnSignup(p, data)
	local singleSignOnUrls = getSingleSignOnUrls()
	local signup = singleSignOnUrls.signup
	local value = {
		username = data.username,
		password = data.password,
		gender = data.gender,
		birthday = data.birthday,
		locale = data.locale,
		email = data.email,
		agreementIds = data.agreementIds,
		isTosAgreementBoxChecked = true,
		isExpressSignup = data.isExpressSignup,
		accountLinkParameters =
			if singleSignOnUrls.linkingPlatform then {
				LinkingPlatform = singleSignOnUrls.linkingPlatform,
			} else nil,

		auditSystemContent = if GetFFlagEnableAuditForSso() and data.capturedAuditContent and next(data.capturedAuditContent) ~= nil
			then {
				capturedAuditContent = data.capturedAuditContent,
				additionalAuditContent = data.additionalAuditContent,
			}
			else nil,
	}

	local postBody = HttpService:JSONEncode(value)

	if signup then
		local signup2 = signup()
		return consoleAuthRequestWrapper(p, signup2, "POST", { postBody = postBody, maxRetryCount = 0 })
	end
	return Promise.reject(SignUpV2ErrorCodes.TokenValidationFailed)
end

function SignUpRequests.expressLinkedSignup(p, locale, agreementIds)
	local singleSignOnUrls = getSingleSignOnUrls()
	local signup = singleSignOnUrls.signup
	local linkingPlatform = singleSignOnUrls.linkingPlatform
	if not signup or linkingPlatform == nil or type(locale) ~= "string" then
		return Promise.reject(SignUpV2ErrorCodes.TokenValidationFailed)
	end

	local postBody = HttpService:JSONEncode({
		signupType = "Express",
		locale = locale,
		agreementIds = agreementIds,
		accountLinkParameters = { LinkingPlatform = linkingPlatform },
	})

	return consoleAuthRequestWrapper(
		p,
		signup(),
		"POST",
		{ postBody = postBody, maxRetryCount = 0 },
		true
	)
end

return SignUpRequests