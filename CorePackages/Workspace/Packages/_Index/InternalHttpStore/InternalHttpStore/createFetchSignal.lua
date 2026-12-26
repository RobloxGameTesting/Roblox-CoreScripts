local parent = script.Parent

local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local HttpSignals = require(parent2.HttpSignals)
local Http = require(parent2.Http)

local StatusCodes = Http.StatusCodes
local HttpStoreTypes = require(parent.HttpStoreTypes)

local createParsedResponse = require(parent.createParsedResponse)

local MrRouterHeaders = Http.MrRouterHeaders

local statusCodeSet = {
	[StatusCodes.REQUEST_TIMEOUT] = true,
	[StatusCodes.SERVICE_UNAVAILABLE] = true,
	[StatusCodes.GATEWAY_TIMEOUT] = true,
}

local function createHttpFetchWithRetry(options)
	local maxRetryCount = options.MaxRetryCount or 4
	local retryJitterMinMs = options.RetryJitterMinMs or 0
	local retryJitterMaxMs = options.RetryJitterMaxMs or 4000

	local thread
	local fn

	local signal, fn2 = Signals.createSignal(0)
	local signal2, fn3 = Signals.createSignal(false)

	local function cleanupCurrentFetch() -- 2 equivalent calls inferred from this helper
		if thread ~= nil then
			task.cancel(thread)
			thread = nil
		end
		if fn ~= nil then
			fn()
			fn = nil
		end
	end

	local function dispose()
		fn3(true)
		cleanupCurrentFetch() -- inferred equivalent call
	end

	local function scheduleRetry(p: number?)
		if thread ~= nil then
			return
		end

		local duration = p
		if duration == nil or duration > 16 then
			local v = math.pow(2, signal() + 1)
			local difference = retryJitterMaxMs - retryJitterMinMs
			local v2 = (retryJitterMinMs + math.random() * difference) / 1000
			duration = math.max(v + v2, 0)
		end

		thread = task.delay(duration, function()
			thread = nil
			fn2(function(x)
				return x + 1
			end)
		end)
	end

	local computed = Signals.createComputed(function(p)
		local xRetryAttempt = signal(p)

		local v = options
		if xRetryAttempt > 0 then
			v = table.clone(options)
			local clone = if options.Headers then table.clone(options.Headers) else {}
			clone["X-Retry-Attempt"] = tostring(xRetryAttempt)
			v.Headers = clone
		end
		cleanupCurrentFetch() -- inferred equivalent call

		local fetched, v2 = HttpSignals.fetch(v)
		fn = v2
		return fetched
	end)

	local computed2 = Signals.createComputed(function(p)
		local result = signal2(p)
		if result then
			return { status = "error", error = { HttpError = Enum.HttpError.Aborted } }
		end

		local fn = computed(p)
		local result2 = fn(p)

		if result2.status == "pending" then
			return result2
		end

		if result2.status == "success" then
			local data = result2.data
			local statusCode = data.StatusCode

			if data.Stats and data.Stats.WasRequestRetried then
				return result2
			end

			if statusCode >= 200 and statusCode < 400 then
				return result2
			end

			if signal() < maxRetryCount then
				if statusCodeSet[statusCode] then
					scheduleRetry()
					return { status = "pending" }
				elseif data.IsPrefetch and statusCode == StatusCodes.UNAUTHORIZED then
					scheduleRetry()
					return { status = "pending" }
				elseif statusCode == StatusCodes.TOO_MANY_REQUESTS and data.Headers["Retry-After"] then
					local retryAfter = tonumber(data.Headers["Retry-After"])
					if retryAfter ~= nil and retryAfter <= 16 then
						scheduleRetry(retryAfter)
						return { status = "pending" }
					end
				end
			end

			return result2
		elseif result2.status == "error" then
			if signal() < maxRetryCount then
				scheduleRetry()
				return { status = "pending" }
			end
			return result2
		end

		return result2
	end)

	return computed2, dispose
end

local function createFetchHttpHandler(data)
	if data.MaxRetryCount ~= nil and data.MaxRetryCount < 0 then
		error(`MaxRetryCount must be >= 0, was provided: {data.MaxRetryCount}`)
	end

	if
		data.RetryJitterMinMs ~= nil
		and data.RetryJitterMaxMs ~= nil
		and data.RetryJitterMinMs >= data.RetryJitterMaxMs
	then
		error("RetryJitterMinMs must be smaller than RetryJitterMaxMs if both are provided")
	end

	local v = data
	local headers = MrRouterHeaders.injectMrRouterHeaders(data.Headers)
	if headers ~= data.Headers then
		v = table.clone(data)
		v.Headers = headers
	end

	local httpFetchWithRetry, dispose = createHttpFetchWithRetry(v)

	local parsedResponse = createParsedResponse(httpFetchWithRetry, v)

	return parsedResponse, dispose
end

return createFetchHttpHandler