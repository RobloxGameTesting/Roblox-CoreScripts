local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local buildSduiRequestHeaders = require(SduiSharedUtilities.buildSduiRequestHeaders)
local FFlagSduiMrRouterHeaders = require(SduiSharedUtilities.Flags.FFlagSduiMrRouterHeaders)

local function deadlineRejection(deadlineSec: number) -- 2 equivalent calls inferred from this helper
	return {
		stats = {},
		statusMessage = `SDUI request exceeded its {deadlineSec}s deadline`,
	}
end

local function sendSduiHttpRequest(data)
	local network = data.network or HttpClient.createRequestInternalNetwork({ transportFailuresAsResponses = true })
	if data.retry then
		network = HttpClient.withRetry(network, data.retry)
	end

	local deadlineSec = data.deadlineSec
	local flag = false
	local delivery = data.delivery
	local onMessage = if delivery.mode == "streaming" then delivery.onMessage else nil
	if onMessage ~= nil and deadlineSec ~= nil then
		local previousOnMessage = onMessage
		onMessage = function(p: string)
			flag = true
			previousOnMessage(p)
		end
	end

	local request = HttpClient.createRequest({
		networkImpl = network,
		method = data.method,
		url = data.url,
		body = data.body,

		headers =
			if FFlagSduiMrRouterHeaders then buildSduiRequestHeaders(data.accept, nil) else { Accept = data.accept },
		encode = HttpClient.encodeRaw(data.contentType or "application/json"),
		decode = function(data)
			if
				data.statusCode >= 400
				or data.httpError ~= nil and data.httpError ~= Enum.HttpError.OK
				or data.wasTransportFailure == true
			then
				return
					nil,
					`Http request not successful StatusCode {data.statusCode} HttpError {data.httpError}`,
					data.statusCode
			end

			return data, nil, nil
		end,
		analyticsKey = data.analyticsKey,
		onMessage = onMessage,
		priority = data.priority,
	})

	local result = HttpClient.asPromise(request):catch(function(err)
		return Promise.reject(err.response or {
			stats = {},
			statusMessage = err.errorMessage,
		})
	end)

	if deadlineSec == nil then
		return result
	end

	if delivery.mode == "streaming" then
		local promise = Promise.delay(deadlineSec):andThen(function()
			return if flag then result else Promise.reject(deadlineRejection(deadlineSec)) -- inferred equivalent call
		end)

		return Promise.race({ promise, result })
	end

	return result:timeout(deadlineSec, deadlineRejection(deadlineSec)) -- inferred equivalent call
end

return sendSduiHttpRequest