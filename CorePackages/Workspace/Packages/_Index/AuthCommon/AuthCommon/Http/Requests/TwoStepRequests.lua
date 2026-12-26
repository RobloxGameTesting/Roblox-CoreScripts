local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")
local Url = require(parent.Http).Url
local consoleAuthRequestWrapper = require(parent.Http).Utils.ConsoleAuthRequestWrapper

local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local FFlagEnableLuaAccountSwitch = require(parent.SharedFlags).FFlagEnableLuaAccountSwitch

local TwoStepRequests = {}

function TwoStepRequests.configuration(callback, p: number)
	local text = string.format("%sv1/users/%d/configuration", Url.TWOSTEPVERIFICATION_URL, p)

	return callback(text, "GET")
end

function TwoStepRequests.resend(callback, username, ticket)
	local text = string.format("%sv1/twostepverification/resend", Url.AUTH_URL)
	local postBody = HttpService:JSONEncode({
		username = username,
		ticket = ticket,
		actionType = "Login",
	})

	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end

function TwoStepRequests.verify(callback, username, ticket, code, rememberDevice)
	local text = string.format("%sv1/twostepverification/verify", Url.AUTH_URL)
	local postBody = HttpService:JSONEncode({
		username = username,
		ticket = ticket,
		code = code,
		rememberDevice = rememberDevice,
		actionType = "Login",
	})

	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end

function TwoStepRequests.login(callback, p, challengeId, verificationToken, rememberDevice)
	local text = string.format("%sv3/users/%s/two-step-verification/login", Url.AUTH_URL, p)
	local appFeaturePolicies = getAppFeaturePolicies()
	local postBody = HttpService:JSONEncode({
		challengeId = challengeId,
		verificationToken = verificationToken,
		rememberDevice = rememberDevice,
		accountBlob = FFlagEnableLuaAccountSwitch and AppStorageUtilities.getAccountBlob() or nil,
		accountLinkParameters = if appFeaturePolicies.getLinkingPlatform()
			then {
				LinkingPlatform = appFeaturePolicies.getLinkingPlatform(),
			}
			else nil,
	})

	if appFeaturePolicies.getUseSingleSignOn() and appFeaturePolicies.getLinkedAuthEndpointsEnabled() then
		return consoleAuthRequestWrapper(callback, text, "POST", {
			postBody = postBody,
			maxRetryCount = 0,
		})
	end
	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end

return TwoStepRequests