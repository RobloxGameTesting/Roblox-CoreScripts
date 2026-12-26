local types = require(script.Parent.types)

local RequestFailureKind = types.RequestFailureKind

local function classifyRequestFailure(data)
	if data.status == "pending" then
		return { kind = RequestFailureKind.Timeout }
	end

	local response = data.response

	if data.errorCode ~= nil then
		return {
			kind = RequestFailureKind.RpcError,
			httpStatusCode = if response ~= nil then response.statusCode else nil,
		}
	end

	if response ~= nil then
		if response.wasTransportFailure then
			return { kind = RequestFailureKind.Transport }
		end

		if response.statusCode < 200 or response.statusCode >= 300 then
			return {
				kind = RequestFailureKind.Http,
				httpStatusCode = response.statusCode,
			}
		end

		return { kind = RequestFailureKind.Unknown }
	end

	local err = data.error
	if err ~= nil then
		if string.sub(err, 1, 16) == "transport error:" then
			return { kind = RequestFailureKind.Transport }
		end

		local httpStatusCode = tonumber((string.match(err, "^CAS HTTP (%d+)")))
		if httpStatusCode ~= nil then
			return {
				kind = RequestFailureKind.Http,
				httpStatusCode = httpStatusCode,
			}
		end
	end

	return { kind = RequestFailureKind.Unknown }
end

return classifyRequestFailure