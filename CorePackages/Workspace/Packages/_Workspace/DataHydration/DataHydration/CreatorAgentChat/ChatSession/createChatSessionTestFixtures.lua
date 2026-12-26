local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local types = require(script.Parent.Parent.types)

local function makeRequestHandle()
	local signal, fn = Signals.createSignal({ status = "pending" })
	local function succeed(result)
		fn({ status = "succeeded", result = result })
	end
	local function fail(err: string)
		fn({ status = "failed", error = err })
	end
	local v = {
		state = signal,
		dispose = function() end,
	}
	return v, succeed, fail
end

local function makeImmediateSuccess(p) -- 5 equivalent calls inferred from this helper
	local requestHandle, succeed = makeRequestHandle()
	succeed(p)
	return requestHandle
end

local function makeImmediateFailure(p: string)
	local requestHandle, _, fail = makeRequestHandle()
	fail(p)
	return requestHandle
end

local function makeImmediateFailureWithCode(err: string, errorCode: number)
	local signal = Signals.createSignal({ status = "failed", error = err, errorCode = errorCode })
	return {
		state = signal,
		dispose = function() end,
	}
end

local function makeTurnHandle(sessionId: string)
	local v = {
		sessionId = sessionId,
		requestId = nil,
		status = "queued",
		assistantText = "",
		assistantMessages = {},
		assistantMessageOrder = {},
		pendingAgentMessageId = nil,
		pendingAgentMessageContent = {},
		pendingAgentMessageSequenceIndex = nil,
		activitySlots = {},
		activityItems = {},
		toolCalls = {},
		toolCallCount = 0,
		infoUpdate = nil,
		stopReason = nil,
		error = nil,
		errorCode = nil,
		isDone = false,
	}
	local signal, fn = Signals.createSignal(v)
	local signal2, fn2 = Signals.createSignal(false)
	local flag = false
	local turnId
	local dict = {}
	local count = 0
	local latestProcessedSequenceNumberSet = {}
	local maxLatestProcessedSequenceNumber
	local minLatestProcessedSequenceNumber
	local sum = 0

	local function noteProcessedSequenceNumber(latestProcessedSequenceNumber: number) -- 1 equivalent call inferred from this helper
		if latestProcessedSequenceNumberSet[latestProcessedSequenceNumber] == true then
			return
		end
		latestProcessedSequenceNumberSet[latestProcessedSequenceNumber] = true
		if maxLatestProcessedSequenceNumber == nil then
			maxLatestProcessedSequenceNumber = latestProcessedSequenceNumber
			minLatestProcessedSequenceNumber = latestProcessedSequenceNumber
		elseif latestProcessedSequenceNumber > maxLatestProcessedSequenceNumber then
			sum += latestProcessedSequenceNumber - maxLatestProcessedSequenceNumber - 1
			maxLatestProcessedSequenceNumber = latestProcessedSequenceNumber
		elseif latestProcessedSequenceNumber < minLatestProcessedSequenceNumber then
			sum += minLatestProcessedSequenceNumber - latestProcessedSequenceNumber - 1
			minLatestProcessedSequenceNumber = latestProcessedSequenceNumber
		else
			sum -= 1
		end
	end

	local v2 = {
		state = signal,
		getTurnId = function()
			return turnId
		end,
		onNotification = function(p)
			count += 1
			local key = count
			dict[key] = p
			return function()
				dict[key] = nil
			end
		end,
		getLatestProcessedSequenceNumber = function()
			return maxLatestProcessedSequenceNumber
		end,
		hasSequenceGap = function(): boolean
			return sum > 0
		end,
		noteProcessedSequenceNumber = noteProcessedSequenceNumber,
		isAccepted = signal2,
		cancel = function()
			flag = true
			local clone = table.clone(signal(false))
			clone.status = "cancelled"
			clone.isDone = true
			fn(clone)
		end,
	}

	function v2.wasCancelled()
		return flag
	end
	function v2.setTurnId(turnId2: number?)
		turnId = turnId2
	end
	function v2.setLatestProcessedSequenceNumber(latestProcessedSequenceNumber: number)
		noteProcessedSequenceNumber(latestProcessedSequenceNumber) -- inferred equivalent call
	end
	function v2.emitNotification()
		for _, fn in dict do
			fn()
		end
	end
	function v2.markStreaming()
		local clone = table.clone(signal(false))
		clone.status = "streaming"
		fn(clone)
	end
	function v2.markAccepted()
		fn2(true)
	end
	function v2.fail()
		local clone = table.clone(signal(false))
		clone.status = "failed"
		clone.isDone = true
		fn(clone)
	end

	return v2, function(p)
		local v

		if p ~= nil then
			v = p
		else
			v = table.clone(signal(false))
			v.status = "succeeded"
			v.isDone = true
		end
		fn(v)
	end
end

local function defaultDeps()
	local initializeCalls = {}
	local sessionNewCalls = {}
	local sessionLoadCalls = {}
	local sessionLoadResults = {}
	local sessionPromptCalls = {}
	local ingestSessionHistoryCalls = {}
	local ingestSessionHistoryResults = {}
	local sequenceIdSet = {}
	local turnHandles = {}
	local list = {}

	return {
		deps = {
			initialize = function(_)
				table.insert(initializeCalls, #initializeCalls + 1)
				return makeImmediateSuccess({ protocolVersion = 2 }) -- inferred equivalent call
			end,
			sessionNew = function(sessionNewCall)
				table.insert(sessionNewCalls, sessionNewCall)
				return makeImmediateSuccess({ sessionId = "cas-session-1" }) -- inferred equivalent call
			end,
			sessionLoad = function(sessionId, params)
				table.insert(sessionLoadCalls, { sessionId = sessionId, params = params })
				local history = sessionLoadResults[#sessionLoadCalls] or {}
				if history.history ~= nil or history.nextHistoryPageToken ~= nil then
					return makeImmediateSuccess(history) -- inferred equivalent call
				end
				return makeImmediateSuccess({ history = history }) -- inferred equivalent call
			end,
			sessionPrompt = function(sessionPromptCall)
				table.insert(sessionPromptCalls, sessionPromptCall)
				local turnHandle, v = makeTurnHandle(sessionPromptCall.sessionId)
				table.insert(turnHandles, turnHandle)
				table.insert(list, v)
				return turnHandle
			end,
			ingestSessionHistory = function(sessionId, history, afterSequenceId)
				table.insert(ingestSessionHistoryCalls, {
					sessionId = sessionId,
					history = history,
					afterSequenceId = afterSequenceId,
				})
				local ingestSessionHistoryResult = ingestSessionHistoryResults[#ingestSessionHistoryCalls]
				if ingestSessionHistoryResult ~= nil then
					return ingestSessionHistoryResult
				end
				local sequenceIds = {}
				for _, v in history do
					local sequenceId = v.sequenceId
					if typeof(sequenceId) == "number" and (afterSequenceId == nil or sequenceId > afterSequenceId) then
						if sequenceIdSet[sequenceId] ~= true then
							sequenceIdSet[sequenceId] = true
							table.insert(sequenceIds, sequenceId)
						end
						local turnHandle = turnHandles[#turnHandles]
						if turnHandle ~= nil and turnHandle.noteProcessedSequenceNumber ~= nil then
							turnHandle.noteProcessedSequenceNumber(sequenceId)
						end
					end
				end
				return sequenceIds
			end,
			submitToolResult = function(_)
				return makeImmediateSuccess(nil) -- inferred equivalent call
			end,

			getActiveTurnHandle = function(_)
				return turnHandles[#turnHandles]
			end,
			onCasSessionIdChanged = function(_) end,
			rpcTimeoutSeconds = 5,
		},

		initializeCalls = initializeCalls,
		sessionNewCalls = sessionNewCalls,
		sessionLoadCalls = sessionLoadCalls,
		sessionLoadResults = sessionLoadResults,
		sessionPromptCalls = sessionPromptCalls,
		ingestSessionHistoryCalls = ingestSessionHistoryCalls,
		ingestSessionHistoryResults = ingestSessionHistoryResults,
		turnHandles = turnHandles,
		finishLastTurn = function(p)
			local item = list[#list]
			if item ~= nil then
				item(p)
			end
		end,
	}
end

local function awaitTurnHandle(p, timeout: number?)
	local endTime = os.clock() + (timeout or 3)
	while p.getTurnHandle(false) == nil and p.getSetupError(false) == nil and not (os.clock() > endTime) do
		task.wait()
	end
end

local function waitFor(callback, value: number?)
	local endTime = os.clock() + (value or 3)
	while not (callback() or os.clock() > endTime) do
		task.wait()
	end
end

return {
	Types = types,
	makeRequestHandle = makeRequestHandle,
	makeImmediateSuccess = makeImmediateSuccess,
	makeImmediateFailure = makeImmediateFailure,
	makeImmediateFailureWithCode = makeImmediateFailureWithCode,
	makeTurnHandle = makeTurnHandle,
	defaultDeps = defaultDeps,
	awaitTurnHandle = awaitTurnHandle,
	waitFor = waitFor,
}