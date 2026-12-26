local HttpService = game:GetService("HttpService")

local FFlagRoCaptchaTrace = require(script.Parent.FFlagRoCaptchaTrace)

local kindSet = {
	chunk = true,
	summary = true,
}

local function defaultIsPlayer(player): boolean
	return typeof(player) == "Instance" and player:IsA("Player")
end

local function defaultGetUserId(player)
	return player.UserId
end

local function defaultGenerateGuid(): string
	return HttpService:GenerateGUID(false)
end

local function defaultWarn(message: string)
	warn(message)
end

local function isSuccess(p: number?): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and p >= 200 and p < 300
end

local function isRetryable(p: number?): boolean -- 1 equivalent call inferred from this helper
	return p == nil or p == 429 or p >= 500
end

local function describeFailure(p: number?, flag: boolean): string -- 1 equivalent call inferred from this helper
	if flag then
		return "timeout"
	elseif p then
		return string.format("HTTP %d", p)
	end
	return "no response"
end

local function isInteger(value): boolean -- 2 equivalent calls inferred from this helper
	return type(value) == "number" and value > -math.huge and value < math.huge and value % 1 == 0
end

local function validateChunk(data)
	if type(data) ~= "table" then
		return nil, "bad_chunk"
	end

	local kind = data.kind
	if type(kind) ~= "string" or not kindSet[kind] then
		return nil, "bad_chunk"
	end

	local index = data.index
	if type(index) ~= "number" or not isInteger(index) or index < 0 or index > 40 then -- inferred equivalent call
		return nil, "bad_chunk"
	end

	local format = data.format
	if type(format) ~= "string" or format == "" then
		return nil, "bad_chunk"
	end

	local version = data.version
	if type(version) ~= "number" or not isInteger(version) then -- inferred equivalent call
		return nil, "bad_chunk"
	end

	local payload = data.payload
	if type(payload) ~= "string" or payload == "" then
		return nil, "bad_chunk"
	end
	if #payload > 16384 then
		return nil, "too_large"
	end

	if utf8.len(payload) == nil then
		return nil, "bad_chunk"
	end

	return {
		kind = kind,
		index = index,
		format = format,
		version = version,
		payload = payload,
	}, nil
end

local RoCaptchaTrace = {}

function RoCaptchaTrace.mount(data)
	if not FFlagRoCaptchaTrace then
		return nil
	end

	local generateGuid = data.generateGuid or defaultGenerateGuid
	local delay = data.delay or task.delay
	local cancel = data.cancel or task.cancel
	local wait = data.wait or task.wait
	local Warn = data.warn or defaultWarn
	local isPlayer = data.isPlayer or defaultIsPlayer

	local getUserId = data.getUserId or defaultGetUserId

	local dict = {}

	local count = 0

	local function hold(p) -- 2 equivalent calls inferred from this helper
		p.holds += 1
		count += 1
	end

	local function release(p) -- 2 equivalent calls inferred from this helper
		p.holds -= 1
		count -= 1
	end

	local function sleep(seconds: number) -- 1 equivalent call inferred from this helper
		local thread = coroutine.running()
		delay(seconds, function()
			task.spawn(thread)
		end)
		coroutine.yield()
	end

	local function postOnce(p, json: string)
		local done = false
		local v
		local v2 = false
		local thread = coroutine.running()

		local function finish(result: number?, flag: boolean) -- 2 equivalent calls inferred from this helper
			if done then
				return
			end
			done = true
			v = result
			v2 = flag
			if coroutine.status(thread) == "suspended" then
				task.spawn(thread)
			end
		end
		hold(p) -- inferred equivalent call

		task.spawn(function()
			local success, result = pcall(data.postTrace, data.traceUrl, json)
			release(p) -- inferred equivalent call

			finish(if success then result else nil, false) -- inferred equivalent call
		end)

		if not done then
			local thread2 = delay(10, function()
				finish(nil, true) -- inferred equivalent call
			end)
			coroutine.yield()
			if thread2 and coroutine.status(thread2) == "suspended" then
				cancel(thread2)
			end
		end

		return v, v2
	end

	local function startSession(key, challengeId: string)
		if dict[key] ~= nil then
			return
		end
		dict[key] = {
			challengeId = challengeId,
			userId = getUserId(key),
			recordingId = generateGuid(),
			uploadCount = 0,
			attemptCount = 0,
			holds = 0,
			ending = false,
		}
	end

	local function endSession(key)
		local entry = dict[key]
		if not entry or entry.ending then
			return
		end
		entry.ending = true
		delay(30, function()
			if dict[key] == entry then
				dict[key] = nil
			end
		end)
	end

	local function onInvoke(key, data2)
		if not isPlayer(key) then
			return {
				ok = false,
				reason = "no_session",
			}
		end
		local entry = dict[key]
		if not entry then
			return { ok = false, reason = "no_session" }
		end

		local v, reason = validateChunk(data2)
		if not v then
			return { ok = false, reason = reason }
		end

		if entry.holds > 0 then
			return { ok = false, reason = "busy" }
		end
		if entry.uploadCount >= 41 or entry.attemptCount >= 82 then
			return { ok = false, reason = "rate_limited" }
		end

		local len = #v.payload
		local json = HttpService:JSONEncode({
			challengeId = entry.challengeId,
			userId = entry.userId,
			recordingId = entry.recordingId,
			jobId = data.getJobId(),
			placeId = data.getPlaceId(),
			kind = v.kind,
			index = v.index,
			format = v.format,
			version = v.version,
			payload = v.payload,
		})

		hold(entry) -- inferred equivalent call

		local count = 0

		local reason2 = "http_error"
		local v2, v3
		repeat
			count += 1
			entry.attemptCount += 1
			v2, v3 = postOnce(entry, json)
			local v4 = if entry.ending then 1 else 2
			if isSuccess(v2) or not isRetryable(v2) or v4 <= count then -- inferred equivalent call
				break
			end
			if entry.attemptCount >= 82 then
				reason2 = "rate_limited"
				break
			end
			sleep(2 + math.random() * 0.5) -- inferred equivalent call
		until entry.ending

		release(entry) -- inferred equivalent call
		if isSuccess(v2) then -- inferred equivalent call
			entry.uploadCount += 1
			return { ok = true }
		end
		local text = string.format(
			"[RoCaptcha] trace failed: reason=%s last=%s attempts=%d bytes=%d",
			reason2,
			describeFailure(v2, v3), -- inferred equivalent call
			count,
			len
		)
		Warn(text)
		return { ok = false, reason = reason2 }
	end

	data.bindToClose(function()
		while count > 0 do
			wait()
		end
	end)

	local roCaptchaTrace = Instance.new("BindableFunction")
	roCaptchaTrace.Name = "RoCaptchaTrace"
	roCaptchaTrace.OnInvoke = onInvoke

	roCaptchaTrace.Parent = data.ServerStorage

	return {
		startSession = startSession,
		endSession = endSession,
	}
end

return RoCaptchaTrace