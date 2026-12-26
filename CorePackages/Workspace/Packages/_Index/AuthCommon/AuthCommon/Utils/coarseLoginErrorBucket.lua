local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)
local StatusCodes = require(parent.Http).StatusCodes

local byErrorCode = {
	[LoginErrorCodes.IncorrectCValueOrPassword] = "invalidCredentials",
	[LoginErrorCodes.MultipleUsersPerCredential] = "invalidCredentials",
	[LoginErrorCodes.AccountLocked] = "passwordReset",
	[LoginErrorCodes.CTypeNotSupported] = "badRequest",
	[LoginErrorCodes.CValueAndPasswordRequired] = "badRequest",
	[LoginErrorCodes.SecurityQuestions] = "securityQuestions",
}

local byStatusCode = {
	[StatusCodes.TOO_MANY_REQUESTS] = "throttled",
	[StatusCodes.REQUEST_TIMEOUT] = "timeout",
	[StatusCodes.BAD_REQUEST] = "badRequest",
	[StatusCodes.NOT_FOUND] = "notFound",
	[StatusCodes.INTERNAL_SERVER_ERROR] = "serverError",
}

local function coarseLoginErrorBucket(data)
	if typeof(data) ~= "table" then
		return "unknown"
	end
	local entry = byErrorCode[data.errorCode]
	if entry then
		return entry
	end
	if data.HttpError == Enum.HttpError.OK then
		return byStatusCode[data.StatusCode] or "unknown"
	end
	return "unknown"
end

return coarseLoginErrorBucket