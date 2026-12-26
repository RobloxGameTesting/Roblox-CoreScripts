local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")

local Promise = require(parent.Promise)

local SignUpRequests = require(AuthSignup.Requests.SignUpRequests)
local SignUpV2ErrorCodes = require(AuthSignup.Enums.SignUpV2ErrorCodes)
local AppSignupCounterNames = require(AuthSignup.Enums.AppSignupCounterNames)

local NotificationType = require(parent.RobloxAppEnums).NotificationType

local AuthCommon = require(parent.AuthCommon)
local AuthMemStorageKeys = AuthCommon.Enums.AuthMemStorageKeys
local reportEphemeralCounter = AuthCommon.Analytics.reportEphemeralCounter
local shouldSkipLegacyPasswordSaveEvent = AuthCommon.Utils.shouldSkipLegacyPasswordSaveEvent

local StatusCodes = require(parent.Http).StatusCodes

local Logger = require(parent.Loggers).Logger
local SharedFlags = require(parent.SharedFlags)
local FFlagDisableMemStorageServicePasswordEvent = SharedFlags.FFlagDisableMemStorageServicePasswordEvent
local FFlagLuaAppSkipDuplicateIosPasswordSavePrompt = SharedFlags.FFlagLuaAppSkipDuplicateIosPasswordSavePrompt

local CredentialsProtocol = require(parent.CredentialsProtocol)
local Constants = CredentialsProtocol.Constants
local default = CredentialsProtocol.CredentialsProtocol.default

local function signUpRequest(a, b) -- 1 equivalent call inferred from this helper
	return SignUpRequests.signUpV2(a, b, {})
end

return function(p, _, object, _, _, p2, p3, _, _: string?)
	return signUpRequest(p, p2):andThen(function(p) -- inferred equivalent call
		object:BroadcastNotification("", NotificationType.DID_SIGN_UP)

		reportEphemeralCounter(AppSignupCounterNames.Success, 1)

		local v = p2.username and p2.password and string.len(p2.password) > 0

		local shouldSkipLegacyPasswordSaveEvent2 = FFlagLuaAppSkipDuplicateIosPasswordSavePrompt
			and shouldSkipLegacyPasswordSaveEvent(p3 == true and v == true)

		if not FFlagDisableMemStorageServicePasswordEvent and v and not shouldSkipLegacyPasswordSaveEvent2 then
			MemStorageService:Fire(
				AuthMemStorageKeys.AuthenticatedCredentials,
				HttpService:JSONEncode({
					cvalue = p2.username,
					password = p2.password,
					authType = "signup",
				})
			)
		end

		if p3 and p2.password and #p2.password > 0 then
			local value = {
				username = p2.username,
				password = p2.password,
			}

			local json = HttpService:JSONEncode(value)

			default:registerCredentials(
				default.CredentialsTypes.password,
				json,
				Constants.Defaults.PASSWORD_REGISTRATION_CREDENTIALSPROTOCOL_TIMEOUT
			)
				:andThen(function(json)
					local decoded = if json then HttpService:JSONDecode(json) else {}

					if decoded and decoded.errorCode == nil then
						Logger:info("Successfully registered password.")
					else
						Logger:warning("Error registering password: " .. tostring(decoded.errorMsg))
					end
				end, function(err)
					Logger:warning("Error registering password: " .. tostring(err))
				end)
				:await()
		end

		return Promise.resolve(p)
	end, function(data)
		local success, result = pcall(function()
			return HttpService:JSONDecode(data.Body)
		end)

		if success then
			local code = result.errors and result.errors[1] and result.errors[1].code

			reportEphemeralCounter(AppSignupCounterNames.Failure, 1)

			if code == SignUpV2ErrorCodes.Captcha then
				reportEphemeralCounter(AppSignupCounterNames.FailureCaptcha, 1)
			elseif code == SignUpV2ErrorCodes.TooManyAttempts then
				reportEphemeralCounter(AppSignupCounterNames.FailureThrottled, 1)
			elseif code == SignUpV2ErrorCodes.InvalidBirthdate then
				reportEphemeralCounter(AppSignupCounterNames.FailureBirthdayInvalid, 1)
			elseif code == SignUpV2ErrorCodes.InvalidUsername then
				reportEphemeralCounter(AppSignupCounterNames.FailureUsernameInvalid, 1)
			elseif code == SignUpV2ErrorCodes.UsernameAlreadyTaken then
				reportEphemeralCounter(AppSignupCounterNames.FailureUsernameTaken, 1)
			elseif code == SignUpV2ErrorCodes.InvalidPassword then
				reportEphemeralCounter(AppSignupCounterNames.FailurePasswordInvalid, 1)
			elseif code == SignUpV2ErrorCodes.UsernameAndPasswordTheSame then
				reportEphemeralCounter(AppSignupCounterNames.FailurePasswordMatchesUsername, 1)
			elseif code == SignUpV2ErrorCodes.UnavailableInRegion then
				reportEphemeralCounter(AppSignupCounterNames.FailureUnavailableInRegion, 1)
			elseif code == SignUpV2ErrorCodes.PasswordTooSimple then
				reportEphemeralCounter(AppSignupCounterNames.FailurePasswordTooSimple, 1)
			elseif data.HttpError == Enum.HttpError.OK and data.StatusCode == StatusCodes.TOO_MANY_REQUESTS then
				reportEphemeralCounter(AppSignupCounterNames.FailureThrottled, 1)
			elseif data.HttpError == Enum.HttpError.OK and data.StatusCode == StatusCodes.INTERNAL_SERVER_ERROR then
				reportEphemeralCounter(AppSignupCounterNames.FailureInternalServerError, 1)
			elseif data.HttpError == Enum.HttpError.OK and data.StatusCode == StatusCodes.BAD_REQUEST then
				reportEphemeralCounter(AppSignupCounterNames.FailureBadRequest, 1)
			elseif data.HttpError == Enum.HttpError.OK and data.StatusCode == StatusCodes.NOT_FOUND then
				reportEphemeralCounter(AppSignupCounterNames.FailureNotFound, 1)
			else
				reportEphemeralCounter(AppSignupCounterNames.FailureUnknownError, 1)
			end

			return Promise.reject(code)
		end
		return Promise.reject()
	end)
end