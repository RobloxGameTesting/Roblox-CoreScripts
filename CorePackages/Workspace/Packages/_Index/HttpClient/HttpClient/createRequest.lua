local HttpClient = script:FindFirstAncestor("HttpClient")
local parent = HttpClient.Parent

local Resources = require(parent.Resources)
local Signals = require(parent.Signals)

local types = require(script.Parent.types)
local encoders = require(script.Parent.encoders)
local analytics = require(script.Parent.analytics)

local createSignal = Signals.createSignal
local createResource = Resources.createResource

local function safeDecode(decode, response) -- 1 equivalent call inferred from this helper
	local success, result, v, v2 = pcall(decode, response)
	if not success then
		return nil, `decode error: {tostring(result)}`, nil
	end
	return result, v, v2
end

local function createRequest(data)
	local analytics2 = data.analytics or analytics.defaultAnalytics
	local encode = data.encode or encoders.encodeJson

	local signal, fn = createSignal({ status = "pending" })
	local headers = { Accept = "application/json" }
	if data.headers then
		for k, header in data.headers do
			headers[k] = header
		end
	end

	local body
	if data.body ~= nil then
		local v, v2 = encode(data.body)
		body = v
		headers["Content-Type"] = headers["Content-Type"] or v2
	end

	local resource = createResource(function(callback)
		local flag = false
		local startTime = os.clock()

		local function settleFailed(text: string)
			if flag then
				return
			end
			flag = true
			local v = (os.clock() - startTime) * 1000
			fn({ status = "failed", error = `transport error: {text}` })
			analytics2(data.analyticsKey, data.method, data.url, nil, v, "failed")
		end

		local function settleResponse(response)
			if flag then
				return
			end
			flag = true
			local v = (os.clock() - startTime) * 1000

			if data.statusCodeActions ~= nil then
				local statusCodeAction = data.statusCodeActions[response.statusCode]
				if statusCodeAction ~= nil then
					for _, callback in statusCodeAction do
						local success, result = pcall(callback, response)
						if not success then
							warn(`[HttpClient] {data.analyticsKey} status code action threw: {tostring(result)}`)
						end
					end
				end
			end
			local result, err, errorCode = safeDecode(data.decode, response) -- inferred equivalent call
			local text = err ~= nil and "failed" or "succeeded"

			if err ~= nil then
				fn({ status = "failed", error = err, errorCode = errorCode, response = response })
			else
				fn({ status = "succeeded", result = result, response = response })
			end
			analytics2(data.analyticsKey, data.method, data.url, response, v, text)
		end

		local success, result = pcall(function()
			local fn = data.networkImpl.request({
				url = data.url,
				method = data.method,
				headers = headers,
				body = body,
				onMessage = data.onMessage,
				priority = data.priority,
			}, function(flag, response)
				if flag then
					settleResponse(response)
				else
					settleFailed(tostring(response))
				end
			end)
			callback(function()
				if flag then
					return
				end
				flag = true
				fn()
			end)
		end)

		if not success then
			settleFailed(tostring(result))
		end
	end)

	return {
		state = signal,
		dispose = resource,
	}
end

return createRequest