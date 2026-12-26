local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local SharedFlags = require(parent.SharedFlags)

local types = require(script.Parent.Parent.types)

local constants = require(script.Parent.constants)
local historyPageUtils = require(script.Parent.historyPageUtils)
local sessionDeps = require(script.Parent.sessionDeps)

local FFlagBuildExperienceHistoryPollTelemetry = SharedFlags.FFlagBuildExperienceHistoryPollTelemetry

local function createHistoryPolling(data, callback)
	local function pollSessionHistory(
		p: string,
		afterSequenceId: number?,
		onDroppedChatMessage,
		callback2,
		pollTrigger,
		priorSequenceId: number?
	): boolean
		if callback2() then
			return false
		end

		local result

		if callback ~= nil then
			result = callback(p, nil, callback2)
		else
			local sessionLoad = data.deps.sessionLoad(p, nil)
			result = historyPageUtils.awaitRequestState(sessionLoad.state, os.clock() + data.rpcTimeoutSeconds)
			if result.status == "pending" then
				sessionLoad.dispose()
				return false
			end
		end
		if callback2() or result.status ~= "succeeded" then
			return false
		end

		local sessionLoadHistory = historyPageUtils.getSessionLoadHistory(result.result)
		if #sessionLoadHistory == 0 or callback2() then
			return false
		end

		if callback2() then
			return false
		end

		data.mergeHistoryPage(sessionLoadHistory, data.getNextHistoryPageToken())
		local ingestSessionHistory = data.deps.ingestSessionHistory(p, sessionLoadHistory, afterSequenceId)
		if onDroppedChatMessage ~= nil then
			local v
			if pollTrigger ~= nil then
				v = {
					pollTrigger = pollTrigger,
					appliedFromThisPoll = #ingestSessionHistory,
					priorSequenceId = priorSequenceId,
				}
			end

			for _, v2 in ingestSessionHistory do
				onDroppedChatMessage(v2, v)
			end
		end
		if callback2() then
			return false
		end
		return #ingestSessionHistory > 0
	end

	local function startPollingTurnFromHistory(p: string, activeTurnHandle, options)
		local options2 = options or {}
		local nonNegativeNumber = historyPageUtils.resolveNonNegativeNumber(
			options2.rtnIdleFallbackSeconds,
			constants.getRtnIdleFallbackSeconds()
		)
		local nonNegativeNumber2 = historyPageUtils.resolveNonNegativeNumber(
			options2.rtnSequenceGapFallbackSeconds,
			constants.getRtnSequenceGapFallbackSeconds()
		)
		local positiveNumber = historyPageUtils.resolvePositiveNumber(
			options2.pollMinIntervalSeconds,
			constants.getPollMinIntervalSeconds()
		)
		local positiveNumber2 = historyPageUtils.resolvePositiveNumber(
			options2.pollMaxIntervalSeconds,
			constants.getPollMaxIntervalSeconds()
		)
		if positiveNumber2 < positiveNumber then
			positiveNumber2 = positiveNumber
		end

		local afterSequenceId = options2.afterSequenceId
		if afterSequenceId ~= nil and activeTurnHandle.setHistoryBoundary ~= nil then
			activeTurnHandle.setHistoryBoundary(afterSequenceId)
		end
		local noteProcessedSequenceNumber = activeTurnHandle.noteProcessedSequenceNumber
		if afterSequenceId ~= nil and noteProcessedSequenceNumber ~= nil then
			noteProcessedSequenceNumber(afterSequenceId)
		end

		local flag = false
		local flag2 = false
		local flag3 = false
		local lastSequenceGap = false
		local flag4 = false
		local currentPositiveNumber = positiveNumber
		local lastTime = os.clock()
		local debounce = false
		local count = 0
		local count2 = 0
		local count3 = 0

		local function shouldStopPolling() -- 6 equivalent calls inferred from this helper
			return flag
				or activeTurnHandle.state(false).isDone
				or data.getCasSessionId() ~= p
				or activeTurnHandle.isCurrentOwner ~= nil and not activeTurnHandle.isCurrentOwner()
		end

		local fn

		local function stopPolling() -- 3 equivalent calls inferred from this helper
			if not flag2 then
				return
			end
			flag2 = false
			currentPositiveNumber = positiveNumber
			count3 += 1
		end

		local function startPolling() -- 1 equivalent call inferred from this helper
			if flag2 or shouldStopPolling() then -- inferred equivalent call
				return
			end
			flag2 = true
			currentPositiveNumber = positiveNumber
			fn(0)
		end

		local function updatePollingState() -- 5 equivalent calls inferred from this helper
			if shouldStopPolling() then -- inferred equivalent call
				stopPolling() -- inferred equivalent call
			elseif flag3 or flag4 then
				startPolling() -- inferred equivalent call
			else
				stopPolling() -- inferred equivalent call
			end
		end

		local function refreshSequenceGapState()
			local hasSequenceGap = activeTurnHandle.hasSequenceGap
			local sequenceGap = hasSequenceGap ~= nil and hasSequenceGap()
			if sequenceGap == lastSequenceGap then
				return
			end

			lastSequenceGap = sequenceGap
			flag4 = false
			count2 += 1
			local thisCount = count2
			if sequenceGap then
				task.delay(nonNegativeNumber2, function()
					if thisCount ~= count2 or shouldStopPolling() or not lastSequenceGap then -- inferred equivalent call
						return
					end
					flag4 = true
					updatePollingState() -- inferred equivalent call
				end)
			end
			updatePollingState() -- inferred equivalent call
		end

		local function fn2(duration: number)
			if debounce then
				return
			end
			debounce = true
			local thisCount = count
			task.delay(duration, function()
				debounce = false
				if thisCount ~= count or shouldStopPolling() then -- inferred equivalent call
					return
				end

				local duration = nonNegativeNumber - (os.clock() - lastTime)
				if duration > 0 then
					fn2(duration)
					return
				end
				flag3 = true
				updatePollingState() -- inferred equivalent call
			end)
		end

		local function noteRtnActivity() -- 2 equivalent calls inferred from this helper
			lastTime = os.clock()
			flag3 = false
			updatePollingState() -- inferred equivalent call
			fn2(nonNegativeNumber)
		end

		fn = function(duration: number)
			count3 += 1
			local thisCount = count3
			task.delay(duration, function()
				if thisCount ~= count3 or not flag2 or shouldStopPolling() then -- inferred equivalent call
					return
				end

				local pollTrigger
				local latestProcessedSequenceNumber
				if FFlagBuildExperienceHistoryPollTelemetry then
					pollTrigger = flag3 and flag4 and "both" or flag4 and "sequence_gap" or "rtn_idle"
					local getLatestProcessedSequenceNumber = activeTurnHandle.getLatestProcessedSequenceNumber
					if getLatestProcessedSequenceNumber ~= nil then
						latestProcessedSequenceNumber = getLatestProcessedSequenceNumber()
					else
						latestProcessedSequenceNumber = nil
					end
				end
				local result = pollSessionHistory(
					p,
					afterSequenceId,
					options2.onDroppedChatMessage,
					shouldStopPolling,
					pollTrigger,
					latestProcessedSequenceNumber
				)

				if shouldStopPolling() then -- inferred equivalent call
					stopPolling() -- inferred equivalent call

					return
				end

				refreshSequenceGapState()
				updatePollingState() -- inferred equivalent call
				if not flag2 then
					return
				end

				if result then
					currentPositiveNumber = positiveNumber
				else
					currentPositiveNumber = math.min(
						positiveNumber2,
						currentPositiveNumber * constants.getPollBackoffMultiplier()
					)
				end
				fn(currentPositiveNumber)
			end)
		end

		local fn3 = activeTurnHandle.onNotification(function()
			noteRtnActivity() -- inferred equivalent call
			refreshSequenceGapState()
		end)

		refreshSequenceGapState()
		noteRtnActivity() -- inferred equivalent call

		return function()
			flag = true
			count += 1
			count2 += 1
			count3 += 1
			fn3()
		end
	end

	local function startPollingActiveTurn(p: string, options)
		local activeTurnHandle = data.deps.getActiveTurnHandle(p)
		if activeTurnHandle == nil then
			return function() end
		end
		return startPollingTurnFromHistory(p, activeTurnHandle, options)
	end

	return {
		startPollingTurnFromHistory = startPollingTurnFromHistory,
		startPollingActiveTurn = startPollingActiveTurn,
	}
end

return { createHistoryPolling = createHistoryPolling }