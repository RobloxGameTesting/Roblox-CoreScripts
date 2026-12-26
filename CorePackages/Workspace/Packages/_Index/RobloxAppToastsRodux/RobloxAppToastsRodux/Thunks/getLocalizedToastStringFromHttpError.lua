local parent = script:FindFirstAncestor("RobloxAppToastsRodux").Parent
local StatusCodes = require(parent.Http).StatusCodes

local dict = {
	[StatusCodes.BAD_REQUEST] = "Feature.Toast.NetworkingError.SomethingIsWrong",
	[StatusCodes.UNAUTHORIZED] = "Feature.Toast.NetworkingError.Unauthorized",
	[StatusCodes.FORBIDDEN] = "Feature.Toast.NetworkingError.Forbidden",
	[StatusCodes.NOT_FOUND] = "Feature.Toast.NetworkingError.NotFound",
	[StatusCodes.REQUEST_TIMEOUT] = "Feature.Toast.NetworkingError.Timeout",
	[StatusCodes.TOO_MANY_REQUESTS] = "Feature.Toast.NetworkingError.TooManyRequests",
	[StatusCodes.INTERNAL_SERVER_ERROR] = "Feature.Toast.NetworkingError.SomethingIsWrong",
	[StatusCodes.NOT_IMPLEMENTED] = "Feature.Toast.NetworkingError.SomethingIsWrong",
	[StatusCodes.BAD_GATEWAY] = "Feature.Toast.NetworkingError.SomethingIsWrong",
	[StatusCodes.SERVICE_UNAVAILABLE] = "Feature.Toast.NetworkingError.ServiceUnavailable",
	[StatusCodes.GATEWAY_TIMEOUT] = "Feature.Toast.NetworkingError.Timeout",
}

local function getLocalizedToastStringFromHttpError(httpError, key)
	if
		httpError == Enum.HttpError.DnsResolve
		or httpError == Enum.HttpError.ConnectFail
		or httpError == Enum.HttpError.NetFail
		or httpError == Enum.HttpError.SslConnectFail
	then
		return "Feature.Toast.NetworkingError.UnableToConnect"
	elseif httpError == Enum.HttpError.TimedOut then
		return "Feature.Toast.NetworkingError.Timeout"
	end
	if httpError == Enum.HttpError.Aborted then
		return nil
	elseif httpError == Enum.HttpError.OK and key ~= nil and dict[key] ~= nil then
		return dict[key]
	end

	return "Feature.Toast.NetworkingError.SomethingIsWrong"
end

return getLocalizedToastStringFromHttpError