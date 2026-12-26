local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local AcpProtocol = require(script.Parent.Acp.AcpProtocol)
local turnState = require(script.Parent.turnState)
local types = require(script.Parent.types)
local decodeFundingError = require(script.Parent.decodeFundingError)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local FFlagBuildExperiencePromptFailureTelemetry = require(parent.SharedFlags).FFlagBuildExperiencePromptFailureTelemetry
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary

local function createTurnHandle(p: string, requestId, cancel, p2, items)
	local signal, fn = createSignal(p2 or turnState.createEmptyTurnState(p, requestId))

	local turnId
	local dict = {}
	local dict2 = {}
	local count = 1
	local set = {}
	local maxKey
	local minKey
	local sum = 0
	local v

	local function noteProcessedSequenceNumber(key: number): boolean -- 3 equivalent calls inferred from this helper
		if set[key] == true then
			return false
		end

		set[key] = true
		if maxKey == nil then
			maxKey = key
			minKey = key
		elseif key > maxKey then
			sum += key - maxKey - 1
			maxKey = key
		elseif key < minKey then
			sum += minKey - key - 1
			minKey = key
		else
			sum -= 1
		end
		return true
	end

	local function hasSequenceGap(): boolean
		return sum > 0
	end

	if items ~= nil then
		for _, item in items do
			if typeof(item) == "number" then
				noteProcessedSequenceNumber(item) -- inferred equivalent call
			end
		end
	end

	local function onNotification(p)
		local key = count
		count += 1
		dict[key] = p
		return function()
			dict[key] = nil
		end
	end

	local function onUpdate(p)
		local key = count
		count += 1
		dict2[key] = p
		return function()
			dict2[key] = nil
		end
	end

	local function fireUpdateHandlers(update, eventSequenceId: number?)
		for _, fn in dict2 do
			local success, result = pcall(function()
				fn(update, eventSequenceId)
			end)
			if not success then
				warn(("CreatorAgentClient onUpdate handler errored: %s"):format(tostring(result)))
			end
		end
	end

	local function mutate(callback) -- 4 equivalent calls inferred from this helper
		fn(function(p)
			if p.isDone then
				return p
			end
			local clone = table.clone(p)
			callback(clone)
			return clone
		end)
	end

	local function fireHandlers(notification)
		for _, fn in dict do
			local success, result = pcall(function()
				fn(notification)
			end)
			if not success then
				warn(("CreatorAgentClient onNotification handler errored: %s"):format(tostring(result)))
			end
		end
	end

	local function completeFromResponse(response) -- 1 equivalent call inferred from this helper
		if response.error then
			local err = response.error
			mutate(function(state) -- inferred equivalent call
				state.error = tostring(err.message or "JSON-RPC error")
				state.errorCode = tonumber(err.code)
				if FFlagDataHydrationAccountReset then
					state.fundingReason, state.fundingDetails = decodeFundingError(err)
				end
				if FFlagBuildExperiencePromptFailureTelemetry then
					state.requestFailure = { kind = "rpc_error" }
				end
				state.status = "failed"
				state.isDone = true
			end)
		end
	end

	local function getEventSequenceId(update, p) -- 1 equivalent call inferred from this helper
		local sequenceId = update.sequenceId
		if typeof(sequenceId) == "number" then
			return sequenceId
		end

		local sequenceNumber = if p ~= nil then p.sequenceNumber else nil
		return if typeof(sequenceNumber) == "number" then sequenceNumber else nil
	end

	local function applyTerminalUpdate(update) -- 1 equivalent call inferred from this helper
		local isIdle = update.sessionUpdate == "state_change" and update.state == "idle"
		if not isIdle and signal(false).status ~= "queued" then
			return
		end
		mutate(function(state) -- inferred equivalent call
			if state.status == "queued" then
				state.status = "streaming"
			end
			if isIdle then
				local stop_reason = if typeof(update.stop_reason) == "string" then update.stop_reason else "end_turn"
				state.stopReason = stop_reason
				state.status = stop_reason == "cancelled" and "cancelled" or "succeeded"
				state.isDone = true
			end
		end)
	end

	local function dispatchFrame(data, p, flag: boolean?)
		if signal(false).isDone then
			return false
		end

		local v2 = false
		if data.kind == "notification" then
			if data.notification.method == AcpProtocol.Notifications.SessionUpdate then
				local update = data.notification.params and data.notification.params.update
				if update ~= nil then
					local eventSequenceId = getEventSequenceId(update, p) -- inferred equivalent call
					if
						FFlagDataHydrationAccountReset
						and eventSequenceId ~= nil
						and v ~= nil
						and eventSequenceId <= v
					then
						return false
					end
					local result = true
					if eventSequenceId ~= nil then
						result = noteProcessedSequenceNumber(eventSequenceId) -- inferred equivalent call
					end
					if FFlagDataHydrationAccountReset and not result then
						return false
					end
					if turnId == nil then
						turnId = turnState.extractTurnId(update)
					end
					applyTerminalUpdate(update) -- inferred equivalent call
					v2 = result
					if FFlagBuildExperiencePromptFailureTelemetry and result then
						fireUpdateHandlers(update, eventSequenceId)
					end
				end
			end
			if flag ~= false then
				fireHandlers(data.notification)
			end
		elseif data.kind == "response" then
			completeFromResponse(data.response) -- inferred equivalent call
			v2 = data.response.error ~= nil
		end
		return v2
	end

	local function fail(err: string, errorCode: number?, requestFailure, fundingReason, fundingDetails)
		mutate(function(state) -- inferred equivalent call
			state.error = err
			state.errorCode = errorCode
			if FFlagDataHydrationAccountReset then
				state.fundingReason = fundingReason
				state.fundingDetails = fundingDetails
			end
			if FFlagBuildExperiencePromptFailureTelemetry then
				state.requestFailure = requestFailure
			end

			state.status = "failed"
			state.isDone = true
		end)
	end

	local function markCancelled()
		mutate(function(state) -- inferred equivalent call
			state.status = "cancelled"
			state.stopReason = "cancelled"
			state.isDone = true
		end)
	end

	local signal2
	local markAccepted
	if FFlagBuildExperienceLibrary then
		local fn2
		signal2, fn2 = createSignal(false)
		markAccepted = function()
			fn2(true)
		end
	end

	return {
		state = signal,
		getTurnId = function()
			return turnId
		end,
		onNotification = onNotification,
		onUpdate = onUpdate,
		getLatestProcessedSequenceNumber = function()
			return maxKey
		end,
		hasSequenceGap = hasSequenceGap,
		noteProcessedSequenceNumber = function(value: number)
			noteProcessedSequenceNumber(value) -- inferred equivalent call
		end,
		setHistoryBoundary = if FFlagDataHydrationAccountReset
			then function(p: number)
				if v == nil then
					v = p
				end
			end
			else nil,

		cancel = cancel,
		isAccepted = signal2,
	}, {
		dispatchFrame = dispatchFrame,
		noteProcessedSequenceNumber = noteProcessedSequenceNumber,
		fail = fail,
		markCancelled = markCancelled,
		markAccepted = markAccepted,
		isDone = function()
			return signal(false).isDone
		end,
		requestId = requestId,
	}
end

return createTurnHandle