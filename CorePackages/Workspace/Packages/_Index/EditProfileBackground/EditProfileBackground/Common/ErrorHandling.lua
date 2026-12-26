local httpStatusCode = {
	BAD_REQUEST = 400,
	UNAUTHORIZED = 401,
	FORBIDDEN = 403,
	NOT_FOUND = 404,
	INTERNAL_SERVER_ERROR = 500,
	BAD_GATEWAY = 502,
	SERVICE_UNAVAILABLE = 503,
}

local errorType = {
	TIMEOUT = "timeout",
	AUTHENTICATION = "authentication",
	PERMISSION = "permission",
	VALIDATION = "validation",
	SERVER_ERROR = "server_error",
	NETWORK = "network",
	UNKNOWN = "unknown",
}

local errorMessages = {
	[errorType.TIMEOUT] = "Request timed out. Please try again.",
	[errorType.AUTHENTICATION] = "Authentication failed. Please log in again.",
	[errorType.PERMISSION] = "You don't have permission to update this profile.",
	[errorType.VALIDATION] = "Invalid request. Please check your input.",
	[errorType.SERVER_ERROR] = "Server error. Please try again later.",
	[errorType.NETWORK] = "Network error. Please check your connection and try again.",
	[errorType.UNKNOWN] = "An unexpected error occurred. Please try again.",
}

local v = {
	SAVE_BACKGROUND = "Failed to save background",
	LOAD_BACKGROUND = "Failed to load background",
	UPDATE_PROFILE = "Failed to update profile",
}

local function getErrorType(value)
	if typeof(value) == "table" then
		if value.message and string.find(string.lower(value.message), "timeout") then
			return errorType.TIMEOUT
		end

		local statusCode = value.StatusCode or value.statusCode
		if statusCode then
			if statusCode == httpStatusCode.UNAUTHORIZED then
				return errorType.AUTHENTICATION
			elseif statusCode == httpStatusCode.FORBIDDEN then
				return errorType.PERMISSION
			elseif statusCode == httpStatusCode.BAD_REQUEST then
				return errorType.VALIDATION
			elseif statusCode >= httpStatusCode.INTERNAL_SERVER_ERROR then
				return errorType.SERVER_ERROR
			end
		end
	elseif typeof(value) == "string" then
		if string.find(string.lower(value), "timeout") then
			return errorType.TIMEOUT
		elseif string.find(string.lower(value), "network") or string.find(string.lower(value), "connection") then
			return errorType.NETWORK
		end
	end

	return errorType.UNKNOWN
end

local function getErrorMessage(value, key)
	local errorType = getErrorType(value)
	local errorMessage = errorMessages[errorType]

	if key and v[key] then
		return errorMessage or v[key]
	end

	return errorMessage or v.SAVE_BACKGROUND
end

return {
	HttpStatusCode = httpStatusCode,
	ErrorType = errorType,
	ERROR_MESSAGES = errorMessages,
	DEFAULT_ERROR_MESSAGES = v,
	getErrorType = getErrorType,
	getErrorMessage = getErrorMessage,
}