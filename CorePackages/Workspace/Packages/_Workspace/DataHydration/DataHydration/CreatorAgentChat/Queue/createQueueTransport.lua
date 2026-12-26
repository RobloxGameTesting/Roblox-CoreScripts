local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local Signals = require(parent.Signals)

local types = require(script.Parent.Parent.types)
local serverQueueStoreTypes = require(script.Parent.serverQueueStoreTypes)

local effects = {}

local function readErrorReason(data)
	local response = data.response
	if data.errorCode == nil or response == nil then
		return nil
	end
	local responseBody = response.responseBody
	if responseBody == nil or responseBody == "" then
		return nil
	end
	local v = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else responseBody
	local success, result = pcall(HttpService.JSONDecode, HttpService, v)
	if not success or typeof(result) ~= "table" then
		return nil
	end
	local err = result.error
	local data2 = if typeof(err) == "table" then err.data else nil
	local reason = if typeof(data2) == "table" then data2.reason else nil
	return if typeof(reason) == "string" then reason else nil
end

local function awaitHandle(result, timeoutSeconds: number, delay, callback)
	local done = false
	local fn
	local key = {}
	local function settle(p) -- 3 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		if fn ~= nil then
			fn()
		end
		local effect = effects[key]
		effects[key] = nil
		if effect ~= nil then
			effect()
		end
		callback(p)
	end
	local function check(data): boolean
		if data.status == "succeeded" then
			settle({ ok = true, result = data.result }) -- inferred equivalent call
			return true
		elseif data.status == "failed" then
			settle({ -- inferred equivalent call
				ok = false,
				errorCode = data.errorCode,
				errorMessage = data.error,
				errorReason = readErrorReason(data),
			})
			return true
		end
		return false
	end
	if check(result.state(false)) then
		return
	end
	fn = delay(timeoutSeconds, function()
		fn = nil
		settle({ ok = false, errorMessage = "timeout" }) -- inferred equivalent call
	end)
	local effect = Signals.createEffect(function(p)
		check(result.state(p))
	end)
	if done then
		effect()
	else
		effects[key] = effect
	end
end

local function createQueueTransport(p, data)
	local timeoutSeconds = data.timeoutSeconds or 20
	local delay = data.delay or function(duration: number, callback)
		local thread = task.delay(duration, callback)
		return function()
			pcall(task.cancel, thread)
		end
	end
	local meta = { _roblox = { application = data.application } }
	return {
		get = function(sinceVersion: number?, callback)
			local success, result = pcall(p.queueGet, {
				sessionId = data.sessionId,
				sinceVersion = sinceVersion,
				_meta = meta,
			})
			if not success then
				callback({ ok = false, errorMessage = tostring(result) })
				return
			end
			awaitHandle(result, timeoutSeconds, delay, callback)
		end,
		apply = function(ops, callback)
			local success, result = pcall(p.queueApply, {
				sessionId = data.sessionId,
				ops = ops,
				_meta = meta,
			})
			if not success then
				callback({ ok = false, errorMessage = tostring(result) })
				return
			end
			awaitHandle(result, timeoutSeconds, delay, callback)
		end,
	}
end

return createQueueTransport