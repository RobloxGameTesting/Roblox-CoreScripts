local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")
local Promise = require(parent.Promise)
local LoginRequests = require(AuthCommon.Http.Requests.LoginRequests)
local LoginResult = require(AuthCommon.Models.LoginResult)
local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)
local LoginMethods = require(AuthCommon.Enums.LoginMethods)
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)

local FFlagEnableLastLoginMethodTracking = require(parent.SharedFlags).FFlagEnableLastLoginMethodTracking
local FFlagEnableRecordLogin = require(parent.SharedFlags).FFlagEnableRecordLogin

local Logger = require(parent.Loggers).Logger
local recordLogin = require(AuthCommon.Utils.recordLogin)

local function loginByPasskey(p, p2, p3)
	return function(_)
		return LoginRequests.logByPasskey(p, p2, p3):andThen(function(list)
			assert(list, "no login attempt result")
			assert(#list == 1, "no result or more than one result")
			local loginResult = LoginResult.fromJsonData(list[1])
			assert(loginResult, "result invalid")
			if FFlagEnableLastLoginMethodTracking then
				AppStorageUtilities.setLastSuccessfulSignInMethod(LoginMethods.Passkey)
			end
			if FFlagEnableRecordLogin then
				pcall(function()
					recordLogin(loginResult, LoginMethods.Passkey, loginResult.user.name)
				end)
			end
			return loginResult
		end, function(err)
			Logger:error("Error logging in by passkey. Error: {}", err.Body)
			local decoded = HttpService:JSONDecode(err.Body)
			local code = decoded.errors[1].code
			local errorKey = "Authentication.Login.Response.SomethingWentWrong"
			local userFacingMessage = decoded
				and decoded.errors
				and decoded.errors[1]
				and decoded.errors[1].userFacingMessage

			if code == LoginErrorCodes.IncorrectCValueOrPassword then
				errorKey = "Authentication.Login.Response.InvalidPasskeyCredential"
			end

			return Promise.reject({
				errorCode = code,
				errorKey = errorKey,
				userFacingMessage = userFacingMessage,
			})
		end)
	end
end

return loginByPasskey