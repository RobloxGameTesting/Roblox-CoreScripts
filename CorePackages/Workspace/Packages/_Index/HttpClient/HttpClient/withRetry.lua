local HttpClient = script:FindFirstAncestor("HttpClient")
local parent = HttpClient.Parent

local mutedError = require(parent.Loggers).mutedError

local types = require(script.Parent.types)

local _ = { maxRetryCount = 4, retryJitterMinMs = 0, retryJitterMaxMs = 4000 }

local v = { [408] = true, [503] = true, [504] = true }

local function backoffSeconds(xRetryAttempt: number, retryJitterMinMs: number, retryJitterMaxMs: number): number -- 1 equivalent call inferred from this helper
	return (retryJitterMinMs + math.random() * (retryJitterMaxMs - retryJitterMinMs))
		* math.pow(2, xRetryAttempt - 1)
		/ 1000
end

local function shouldRetry(data, retryOnStatuses, retryOnHttpErrors): (boolean, number?)
	if data.wasTransportFailure and retryOnHttpErrors == nil then
		return true, nil
	end
	if
		retryOnHttpErrors ~= nil
		and data.httpError ~= nil
		and data.httpError ~= Enum.HttpError.OK
		and retryOnHttpErrors[data.httpError]
	then
		return true, nil
	end
	if retryOnStatuses[data.statusCode] then
		return true, nil
	end
	if data.statusCode == 429 and data.headers ~= nil then
		local retryafter = tonumber(data.headers["retry-after"])
		if retryafter ~= nil and retryafter <= 16 then
			return true, retryafter
		end
	end
	return false, nil
end

local function withRetry(p, options)
	local options2 = options or {}
	local maxRetryCount = options2.maxRetryCount or 4
	local retryJitterMinMs = options2.retryJitterMinMs or 0
	local retryJitterMaxMs = options2.retryJitterMaxMs or 4000
	local retryOnStatuses = options2.retryOnStatuses or v
	local retryOnHttpErrors = options2.retryOnHttpErrors
	local retryBudgetSec = options2.retryBudgetSec

	if maxRetryCount < 0 then
		mutedError(`withRetry: maxRetryCount must be >= 0, got {maxRetryCount}; falling back to default`)
		maxRetryCount = 4
	end
	if retryJitterMinMs >= retryJitterMaxMs then
		mutedError(
			`withRetry: retryJitterMinMs ({retryJitterMinMs}) must be < retryJitterMaxMs ({retryJitterMaxMs}); falling back to default`
		)
		retryJitterMinMs = 0
		retryJitterMaxMs = 4000
	end
	if retryBudgetSec ~= nil and retryBudgetSec <= 0 then
		mutedError(`withRetry: retryBudgetSec must be > 0, got {retryBudgetSec}; ignoring the budget`)
		retryBudgetSec = nil
	end

	local function request(p2, callback)
		local xRetryAttempt = 0
		local startTime = os.clock()
		local flag = false
		local flag2 = false
		local fn
		local thread

		local onMessage = p2.onMessage

		local function handleMessage(message: string)
			flag2 = true

			onMessage(message)
		end

		local function fn2()
			if flag then
				return
			end
			local v = p2
			if onMessage ~= nil then
				v = table.clone(p2)
				v.onMessage = handleMessage
			end
			if xRetryAttempt > 0 then
				local clone = if p2.headers then table.clone(p2.headers) else {}
				clone["X-Retry-Attempt"] = tostring(xRetryAttempt)
				if v == p2 then
					v = table.clone(p2)
				end
				v.headers = clone
				if options2.onRetry ~= nil then
					options2.onRetry(xRetryAttempt)
				end
			end

			fn = p.request(v, function(p, data)
				fn = nil
				if flag then
					return
				end

				if flag2 then
					callback(p, data)
					return
				end

				local v
				if p then
					local success, retryafter = shouldRetry(data, retryOnStatuses, retryOnHttpErrors)
					if not (success and xRetryAttempt < maxRetryCount) then
						callback(true, data)
						return
					end
					v = retryafter
				elseif retryOnHttpErrors ~= nil or xRetryAttempt >= maxRetryCount then
					callback(false, data)
					return
				end

				xRetryAttempt += 1
				local duration = v or backoffSeconds(xRetryAttempt, retryJitterMinMs, retryJitterMaxMs) -- inferred equivalent call
				if
					retryBudgetSec ~= nil
					and startTime ~= nil
					and os.clock() - startTime + duration >= retryBudgetSec
				then
					callback(p, data)
					return
				end
				thread = task.delay(duration, function()
					thread = nil
					fn2()
				end)
			end)
		end

		fn2()

		return function()
			if flag then
				return
			end
			flag = true
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
			if fn ~= nil then
				fn()
				fn = nil
			end
		end
	end

	return { request = request }
end

return withRetry