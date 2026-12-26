-- 11 of 12 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object

local __DEV__ = ReactGlobals.__DEV__
local __YOLO__ = ReactGlobals.__YOLO__

local console = require(Package.Shared).console

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)
local NoLane = ReactFiberLane.NoLane
local NoLanes = ReactFiberLane.NoLanes
local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local mergeLanes = ReactFiberLane.mergeLanes

local ReactFiberNewContext

local function enterDisallowedContextReadInDEV() -- 2 equivalent calls inferred from this helper
	if not ReactFiberNewContext then
		ReactFiberNewContext = require(script.Parent["ReactFiberNewContext.new"])
	end
	ReactFiberNewContext.enterDisallowedContextReadInDEV()
end
local function exitDisallowedContextReadInDEV() -- 2 equivalent calls inferred from this helper
	if not ReactFiberNewContext then
		ReactFiberNewContext = require(script.Parent["ReactFiberNewContext.new"])
	end
	ReactFiberNewContext.exitDisallowedContextReadInDEV()
end
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local Callback = ReactFiberFlags.Callback
local ShouldCapture = ReactFiberFlags.ShouldCapture
local DidCapture = ReactFiberFlags.DidCapture

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local debugRenderPhaseSideEffectsForStrictMode = ReactFeatureFlags.debugRenderPhaseSideEffectsForStrictMode
local enableAllocationTrims = ReactFeatureFlags.enableAllocationTrims

local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local StrictMode = ReactTypeOfMode.StrictMode

local markSkippedUpdateLanes = require(script.Parent.ReactFiberWorkInProgress).markSkippedUpdateLanes

local describeError = require(Package.Shared).describeError

local ConsolePatchingDev = require(Package.Shared).ConsolePatchingDev
local disableLogs = ConsolePatchingDev.disableLogs
local reenableLogs = ConsolePatchingDev.reenableLogs

local New = {}

New.UpdateState = 0

New.ReplaceState = 1

New.ForceUpdate = 2

New.CaptureUpdate = 3

local hasForceUpdate = false

local didWarnUpdateInsideUpdate
local currentlyProcessingQueue

if __DEV__ then
	didWarnUpdateInsideUpdate = false
	currentlyProcessingQueue = nil
	function New.resetCurrentlyProcessingQueue()
		currentlyProcessingQueue = nil
	end
end

local updatePool = table.create(210)
local updatePoolIndex = 210
for i = 1, 210 do
	updatePool[i] = {
		eventTime = -1,
		lane = -1,
		tag = -1,
		payload = nil,
		callback = nil,
		next = nil,
	}
end

function New.initializeUpdateQueue(fiber)
	fiber.updateQueue = {
		baseState = fiber.memoizedState,
		firstBaseUpdate = nil,
		lastBaseUpdate = nil,
		shared = { pending = nil },
		effects = nil,
	}
end

function New.cloneUpdateQueue(current, workInProgress)
	local queue = workInProgress.updateQueue
	local currentQueue = current.updateQueue
	if queue == currentQueue then
		local clone = table.clone(currentQueue)

		workInProgress.updateQueue = clone
	end
end

function New.createUpdate(eventTime: number, lane, payload, callback)
	if updatePoolIndex > 0 then
		local update = updatePool[updatePoolIndex]
		updatePool[updatePoolIndex] = nil
		updatePoolIndex -= 1

		update.eventTime = eventTime
		update.lane = lane
		update.tag = 0
		update.payload = payload
		update.callback = callback

		return update
	end

	return {
		eventTime = eventTime,
		lane = lane,
		tag = 0,

		payload = payload,
		callback = callback,
		next = nil,
	}
end

function New.enqueueUpdate(fiber, update)
	local updateQueue = fiber.updateQueue
	if updateQueue == nil then
		return
	end

	local sharedQueue = updateQueue.shared
	local pending = sharedQueue.pending
	if pending == nil then
		update.next = update
	else
		update.next = pending.next
		pending.next = update
	end
	sharedQueue.pending = update

	if __DEV__ and currentlyProcessingQueue == sharedQueue and not didWarnUpdateInsideUpdate then
		console.error(
			"An update (setState, replaceState, or forceUpdate) was scheduled from inside an update function. Update functions should be pure, with zero side-effects. Consider using componentDidUpdate or a callback."
		)

		didWarnUpdateInsideUpdate = true
	end
end

function New.enqueueCapturedUpdate(workInProgress, capturedUpdate)
	local queue = workInProgress.updateQueue

	local current = workInProgress.alternate
	if current ~= nil then
		local currentQueue = current.updateQueue
		if queue == currentQueue then
			local newFirst
			local newLast
			local newLast2
			local firstBaseUpdate = queue.firstBaseUpdate
			if firstBaseUpdate ~= nil then
				local update = firstBaseUpdate
				repeat
					local clone = {
						eventTime = update.eventTime,
						lane = update.lane,

						tag = update.tag,
						payload = update.payload,
						callback = update.callback,
						next = nil,
					}

					if newLast == nil then
						newLast = clone
						newFirst = clone
					else
						newLast.next = clone
						newLast = clone
					end

					update = update.next
				until update == nil

				if newLast == nil then
					newLast2 = capturedUpdate
					newFirst = capturedUpdate
				else
					newLast.next = capturedUpdate
					newLast2 = capturedUpdate
				end
			else
				newLast2 = capturedUpdate
				newFirst = capturedUpdate
			end
			workInProgress.updateQueue = {
				baseState = currentQueue.baseState,
				firstBaseUpdate = newFirst,
				lastBaseUpdate = newLast2,
				shared = currentQueue.shared,
				effects = currentQueue.effects,
			}

			return
		end
	end

	local lastBaseUpdate = queue.lastBaseUpdate
	if lastBaseUpdate == nil then
		queue.firstBaseUpdate = capturedUpdate
	else
		lastBaseUpdate.next = capturedUpdate
	end
	queue.lastBaseUpdate = capturedUpdate
end

local function getStateFromUpdate(workInProgress, queue, update, prevState, nextProps, instance)
	local updateTag = update.tag
	if updateTag == 1 then
		local payload = update.payload
		if type(payload) == "function" then
			if __DEV__ then
				enterDisallowedContextReadInDEV() -- inferred equivalent call
			end

			local nextState = payload(prevState, nextProps)
			if __DEV__ then
				if debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
					disableLogs()
					local ok
					local result
					if __YOLO__ then
						ok = true
						payload(prevState, nextProps)
					else
						ok, result = xpcall(payload, describeError, prevState, nextProps)
					end

					reenableLogs()

					if not ok then
						error(result)
					end
				end
				exitDisallowedContextReadInDEV() -- inferred equivalent call
			end
			return nextState
		end

		return payload
	elseif updateTag == 3 or updateTag == 0 then
		if updateTag == 3 then
			workInProgress.flags = bit32.bor(
				bit32.band(workInProgress.flags, bit32.bnot(ShouldCapture)),
				DidCapture
			)
		end

		local payload = update.payload
		local partialState

		if type(payload) == "function" then
			if __DEV__ then
				enterDisallowedContextReadInDEV() -- inferred equivalent call
			end

			partialState = payload(prevState, nextProps)
			if __DEV__ then
				if debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
					disableLogs()
					local ok
					local result
					if __YOLO__ then
						ok = true
						payload(prevState, nextProps)
					else
						ok, result = xpcall(payload, describeError, prevState, nextProps)
					end

					reenableLogs()

					if not ok then
						error(result)
					end
				end
				exitDisallowedContextReadInDEV() -- inferred equivalent call
			end
		else
			partialState = payload
		end
		if partialState == nil then
			return prevState
		end

		if enableAllocationTrims then
			local newState
			if type(prevState) == "table" and getmetatable(prevState) == nil then
				newState = table.clone(prevState)
			else
				newState = Object.assign({}, prevState)
			end
			return Object.assign(newState, partialState)
		end

		return Object.assign({}, prevState, partialState)
	end
	if updateTag == 2 then
		hasForceUpdate = true
		return prevState
	end
	return prevState
end
New.getStateFromUpdate = getStateFromUpdate

function New.processUpdateQueue(workInProgress, props, instance, renderLanes)
	local queue = workInProgress.updateQueue

	hasForceUpdate = false

	if __DEV__ then
		currentlyProcessingQueue = queue.shared
	end

	local firstBaseUpdate = queue.firstBaseUpdate
	local lastBaseUpdate = queue.lastBaseUpdate

	local pendingQueue = queue.shared.pending
	if pendingQueue ~= nil then
		queue.shared.pending = nil

		local firstPendingUpdate = pendingQueue.next
		pendingQueue.next = nil

		if lastBaseUpdate == nil then
			firstBaseUpdate = firstPendingUpdate
		else
			lastBaseUpdate.next = firstPendingUpdate
		end

		local current = workInProgress.alternate
		if current ~= nil then
			local currentQueue = current.updateQueue
			local currentLastBaseUpdate = currentQueue.lastBaseUpdate
			if currentLastBaseUpdate ~= pendingQueue then
				if currentLastBaseUpdate == nil then
					currentQueue.firstBaseUpdate = firstPendingUpdate
				else
					currentLastBaseUpdate.next = firstPendingUpdate
				end
				currentQueue.lastBaseUpdate = pendingQueue
			end
		end
	end

	if firstBaseUpdate ~= nil then
		local newState = queue.baseState

		local newLanes = NoLanes

		local newBaseState
		local newFirstBaseUpdate
		local newLastBaseUpdate

		local update = firstBaseUpdate
		while true do
			local updateLane = update.lane
			local updateEventTime = update.eventTime
			if isSubsetOfLanes(renderLanes, updateLane) then
				if newLastBaseUpdate ~= nil then
					local clone = {
						eventTime = updateEventTime,
						lane = NoLane,
						tag = update.tag,
						payload = update.payload,
						callback = update.callback,
						next = nil,
					}

					newLastBaseUpdate.next = clone
					newLastBaseUpdate = clone
				end

				newState = getStateFromUpdate(
					workInProgress,
					queue,
					update,
					newState,
					props,
					instance
				)
				local callback = update.callback
				if callback ~= nil and update.lane ~= NoLane then
					workInProgress.flags = bit32.bor(workInProgress.flags, Callback)
					local effects = queue.effects
					if effects == nil then
						queue.effects = { update }
					else
						table.insert(effects, update)
					end
				end
			else
				local clone = {
					eventTime = updateEventTime,
					lane = updateLane,
					tag = update.tag,
					payload = update.payload,
					callback = update.callback,
					next = nil,
				}

				if newLastBaseUpdate == nil then
					newFirstBaseUpdate = clone
					newLastBaseUpdate = clone
					newBaseState = newState
				else
					newLastBaseUpdate.next = clone
					newLastBaseUpdate = clone
				end

				newLanes = mergeLanes(newLanes, updateLane)
			end

			update = update.next
			if update == nil then
				local pendingQueue = queue.shared.pending
				if pendingQueue == nil then
					break
				end

				local firstPendingUpdate = pendingQueue.next

				pendingQueue.next = nil
				update = firstPendingUpdate
				queue.lastBaseUpdate = pendingQueue
				queue.shared.pending = nil
			end
		end

		if newLastBaseUpdate == nil then
			newBaseState = newState
		end

		queue.baseState = newBaseState
		queue.firstBaseUpdate = newFirstBaseUpdate
		queue.lastBaseUpdate = newLastBaseUpdate

		markSkippedUpdateLanes(newLanes)
		workInProgress.lanes = newLanes
		workInProgress.memoizedState = newState
	end

	if __DEV__ then
		currentlyProcessingQueue = nil
	end
end

local function callCallback(callback, context) -- 1 equivalent call inferred from this helper
	if type(callback) ~= "function" then
		error(
			string.format(
				"Invalid argument passed as callback. Expected a function. Instead received: %s",
				tostring(callback)
			)
		)
	end

	callback(context)
end

function New.resetHasForceUpdateBeforeProcessing()
	hasForceUpdate = false
end

function New.checkHasForceUpdateAfterProcessing()
	return hasForceUpdate
end

function New.commitUpdateQueue(finishedWork, finishedQueue, instance)
	local effects = finishedQueue.effects
	finishedQueue.effects = nil
	if effects ~= nil then
		for _, effect in effects do
			local callback = effect.callback
			if callback ~= nil then
				callCallback(callback, instance) -- inferred equivalent call
			end

			table.clear(effect)
			table.insert(updatePool, effect)
			updatePoolIndex += 1
		end
	end
end

return New