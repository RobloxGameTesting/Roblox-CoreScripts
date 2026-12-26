-- 136 of 138 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: readFromUnsubcribedMutableSource, the main chunk

local function unimplemented(message: string) -- 1 equivalent call inferred from this helper
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. message)
	error("FIXME (roblox): " .. message .. " is unimplemented")
end
local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object

local __DEV__ = ReactGlobals.__DEV__

local createRef = require(Package.React).createRef
local createBinding = require(Package.React).createBinding

local console = require(Package.Shared).console
local MemoValues = require(Package.Shared).MemoValues

local Shared = require(Package.Shared)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactHookEffectTags = require(script.Parent.ReactHookEffectTags)

local ReactSharedInternals = require(Package.Shared).ReactSharedInternals
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableDebugTracing = ReactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = ReactFeatureFlags.enableSchedulingProfiler
local enableNewReconciler = ReactFeatureFlags.enableNewReconciler

local enableDoubleInvokingEffects = ReactFeatureFlags.enableDoubleInvokingEffects
local enableAllocationTrims = ReactFeatureFlags.enableAllocationTrims
local enableHookDoubleBuffering = ReactFeatureFlags.enableHookDoubleBuffering

local DebugTracingMode = require(script.Parent.ReactTypeOfMode).DebugTracingMode
local NoLane = ReactFiberLane.NoLane
local NoLanes = ReactFiberLane.NoLanes

local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local mergeLanes = ReactFiberLane.mergeLanes
local removeLanes = ReactFiberLane.removeLanes
local markRootEntangled = ReactFiberLane.markRootEntangled
local markRootMutableRead = ReactFiberLane.markRootMutableRead

local ReactFiberNewContextnew = require(script.Parent["ReactFiberNewContext.new"])
local readContext = ReactFiberNewContextnew.readContext
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local UpdateEffect = ReactFiberFlags.Update
local PassiveEffect = ReactFiberFlags.Passive
local PassiveStaticEffect = ReactFiberFlags.PassiveStatic
local MountLayoutDevEffect = ReactFiberFlags.MountLayoutDev
local MountPassiveDevEffect = ReactFiberFlags.MountPassiveDev
local HookHasEffect = ReactHookEffectTags.HasEffect
local HookLayout = ReactHookEffectTags.Layout
local HookPassive = ReactHookEffectTags.Passive
local ReactFiberWorkLoopnew = require(script.Parent["ReactFiberWorkLoop.new"])

local warnIfNotCurrentlyActingUpdatesInDEV = ReactFiberWorkLoopnew.warnIfNotCurrentlyActingUpdatesInDEV
local scheduleUpdateOnFiber = ReactFiberWorkLoopnew.scheduleUpdateOnFiber
local warnIfNotScopedWithMatchingAct = ReactFiberWorkLoopnew.warnIfNotScopedWithMatchingAct
local requestEventTime = ReactFiberWorkLoopnew.requestEventTime
local requestUpdateLane = ReactFiberWorkLoopnew.requestUpdateLane
local markSkippedUpdateLanes = ReactFiberWorkLoopnew.markSkippedUpdateLanes
local getWorkInProgressRoot = ReactFiberWorkLoopnew.getWorkInProgressRoot

local warnIfNotCurrentlyActingEffectsInDEV = ReactFiberWorkLoopnew.warnIfNotCurrentlyActingEffectsInDEV

local invariant = require(Package.Shared).invariant
local getComponentName = require(Package.Shared).getComponentName

local function is(x, y): boolean -- 10 equivalent calls inferred from this helper
	return x == y and (x ~= 0 or 1 / x == 1 / y) or x ~= x and y ~= y
end

local markWorkInProgressReceivedUpdate = require(script.Parent["ReactFiberBeginWork.new"]).markWorkInProgressReceivedUpdate

local getIsHydrating = require(script.Parent["ReactFiberHydrationContext.new"]).getIsHydrating

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)
local makeClientId = ReactFiberHostConfig.makeClientId

local ReactMutableSourcenew = require(script.Parent["ReactMutableSource.new"])
local warnAboutMultipleRenderersDEV = ReactMutableSourcenew.warnAboutMultipleRenderersDEV
local getWorkInProgressVersion = ReactMutableSourcenew.getWorkInProgressVersion
local setWorkInProgressVersion = ReactMutableSourcenew.setWorkInProgressVersion
local markSourceAsDirty = ReactMutableSourcenew.markSourceAsDirty

local logStateUpdateScheduled = require(script.Parent.DebugTracing).logStateUpdateScheduled

local markStateUpdateScheduled = require(script.Parent.SchedulingProfiler).markStateUpdateScheduled

local ReactCurrentDispatcher = ReactSharedInternals.ReactCurrentDispatcher

local didWarnAboutMismatchedHooksForComponent

if __DEV__ then
	didWarnAboutMismatchedHooksForComponent = {}
end

local exports = {}

local renderLanes = NoLanes

local currentlyRenderingFiber

local currentHook

local workInProgressHook

local nextStaleEffect
local lastStaleEffect

local didScheduleRenderPhaseUpdate = false

local didScheduleRenderPhaseUpdateDuringThisPass = false

local currentHookNameInDev

local hookTypesDev
local hookTypesUpdateIndexDev = 0

local HooksDispatcherOnMountInDEV
local HooksDispatcherOnMountWithHookTypesInDEV
local HooksDispatcherOnUpdateInDEV
local HooksDispatcherOnRerenderInDEV
local InvalidNestedHooksDispatcherOnMountInDEV
local current2
local current3

local function getHighestIndex(array) -- 2 equivalent calls inferred from this helper
	local highestIndex = 0
	for k, _ in array do
		if k > highestIndex then highestIndex = k end
	end
	return highestIndex
end

local function isArrayOrSparseArray(deps): boolean -- 1 equivalent call inferred from this helper
	if type(deps) ~= "table" then
		return false
	end
	for k, _v in deps do
		if type(k) ~= "number" then
			return false
		end
	end
	return true
end

local function mountHookTypesDev() -- 26 equivalent calls inferred from this helper
	if __DEV__ then
		local hookName = currentHookNameInDev

		if hookTypesDev == nil then
			hookTypesDev = { hookName }
		else
			table.insert(hookTypesDev, hookName)
		end
	end
end

function updateHookTypesDev()
	if __DEV__ then
		local hookName = currentHookNameInDev

		if hookTypesDev ~= nil then
			hookTypesUpdateIndexDev += 1
			if hookTypesDev[hookTypesUpdateIndexDev] ~= hookName then
				warnOnHookMismatchInDev(hookName)
			end
		end
	end
end

local function checkDepsAreArrayDev(deps) -- 6 equivalent calls inferred from this helper
	if __DEV__ and deps ~= nil and not isArrayOrSparseArray(deps) then -- inferred equivalent call
		console.error(
			"%s received a final argument that is not an array (instead, received `%s`). When specified, the final argument must be an array.",
			currentHookNameInDev,
			type(deps)
		)
	end
end

function warnOnHookMismatchInDev(currentHookName)
	if __DEV__ then
		local componentName = getComponentName(currentlyRenderingFiber.type) or "Component"

		if not didWarnAboutMismatchedHooksForComponent[componentName] then
			didWarnAboutMismatchedHooksForComponent[componentName] = true

			if hookTypesDev ~= nil then
				local table_ = ""

				for i = 1, hookTypesUpdateIndexDev do
					local oldHookName = hookTypesDev[i]

					local newHookName = if i == hookTypesUpdateIndexDev then currentHookName else oldHookName

					local row = tostring(i) .. ". " .. (oldHookName or "undefined")

					while string.len(row) < 30 do
						row ..= " "
					end

					row ..= newHookName .. "\n"

					table_ ..= row
				end

				console.error(
					"React has detected a change in the order of Hooks called by %s. This will lead to bugs and errors if not fixed. For more information, read the Rules of Hooks: https://reactjs.org/link/rules-of-hooks\n\n   Previous render            Next render\n   ------------------------------------------------------\n%s   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n",
					componentName,
					table_
				)
			end
		end
	end
end

local function throwInvalidHookError()
	error(
		Error.new(
			[[
Invalid hook call. Hooks can only be called inside of the body of a function component. This could happen for one of the following reasons:
1. You might have mismatching versions of React and the renderer (such as React DOM)
2. You might be breaking the Rules of Hooks
3. You might have more than one copy of React in the same app
See https://reactjs.org/link/invalid-hook-call for tips about how to debug and fix this problem.]]
		)
	)
end

local function areHookInputsEqual(nextDeps, prevDeps): boolean
	if prevDeps == nil then
		if __DEV__ then
			console.error(
				"%s received a final argument during this render, but not during the previous render. Even though the final argument is optional, its type cannot change between renders.",
				currentHookNameInDev
			)
		end
		return false
	end
	local nextDepsLength = getHighestIndex(nextDeps) -- inferred equivalent call
	local prevDepsLength = getHighestIndex(prevDeps) -- inferred equivalent call
	if nextDepsLength ~= prevDepsLength then
		return false
	end

	local minDependencyCount = math.min(prevDepsLength, nextDepsLength)
	for i = 1, minDependencyCount do
		if not is(nextDeps[i], prevDeps[i]) then -- inferred equivalent call
			return false
		end
	end
	return true
end

function exports.bailoutHooks(current, workInProgress, lanes)
	if enableHookDoubleBuffering and current.updateQueue ~= nil then
		current.updateQueue.alternate = nil
	end

	workInProgress.updateQueue = current.updateQueue
	if __DEV__ and enableDoubleInvokingEffects then
		workInProgress.flags = bit32.band(
			workInProgress.flags,
			bit32.bnot(bit32.bor(
				MountPassiveDevEffect,
				PassiveEffect,
				MountLayoutDevEffect,
				UpdateEffect
			))
		)
	else
		workInProgress.flags = bit32.band(
			workInProgress.flags,
			bit32.bnot(bit32.bor(PassiveEffect, UpdateEffect))
		)
	end

	current.lanes = removeLanes(current.lanes, lanes)
end

local _isUpdatingOpaqueValueInRenderPhase = false
function exports.resetHooksAfterThrow()
	ReactCurrentDispatcher.current = exports.ContextOnlyDispatcher

	if didScheduleRenderPhaseUpdate then
		local hook = currentlyRenderingFiber.memoizedState
		while hook ~= nil do
			local queue = hook.queue
			if queue ~= nil then
				queue.pending = nil
			end
			hook = hook.next
		end
		didScheduleRenderPhaseUpdate = false
	end

	renderLanes = NoLanes
	currentlyRenderingFiber = nil

	currentHook = nil
	workInProgressHook = nil
	if enableHookDoubleBuffering then
		nextStaleEffect = nil
		lastStaleEffect = nil
	end

	if __DEV__ then
		hookTypesDev = nil
		hookTypesUpdateIndexDev = 0

		currentHookNameInDev = nil

		_isUpdatingOpaqueValueInRenderPhase = false
	end

	didScheduleRenderPhaseUpdateDuringThisPass = false
end

local function mountWorkInProgressHook()
	local hook
	if enableAllocationTrims then
		hook = { memoizedState = nil, baseState = nil, queue = nil, next = nil }
	else
		hook = { memoizedState = nil, baseState = nil, baseQueue = nil, queue = nil, next = nil }
	end

	if workInProgressHook == nil then
		currentlyRenderingFiber.memoizedState = hook
	else
		workInProgressHook.next = hook
	end
	workInProgressHook = hook

	return workInProgressHook
end

local function updateWorkInProgressHook()
	local nextCurrentHook

	if currentHook == nil then
		local current = currentlyRenderingFiber.alternate
		if current ~= nil then
			nextCurrentHook = current.memoizedState
		else
			nextCurrentHook = nil
		end
	else
		nextCurrentHook = currentHook.next
	end

	local nextWorkInProgressHook
	if workInProgressHook == nil then
		nextWorkInProgressHook = currentlyRenderingFiber.memoizedState
	else
		nextWorkInProgressHook = workInProgressHook.next
	end

	if nextWorkInProgressHook ~= nil then
		workInProgressHook = nextWorkInProgressHook
		local nextWorkInProgressHook = workInProgressHook.next

		currentHook = nextCurrentHook
	else
		if nextCurrentHook == nil then
			error(Error.new("Rendered more hooks than during the previous render."))
		end

		currentHook = nextCurrentHook

		local newHook

		if enableHookDoubleBuffering then
			newHook = currentHook.alternate
			if newHook ~= nil then
				local value = currentHook.memoizedState
				if value ~= nil or newHook.memoizedState ~= nil then
					newHook.memoizedState = value
				end
				local value = currentHook.baseState
				if value ~= nil or newHook.baseState ~= nil then
					newHook.baseState = value
				end
				local value = currentHook.baseQueue
				if value ~= nil or newHook.baseQueue ~= nil then
					newHook.baseQueue = value
				end
				local value = currentHook.queue
				if value ~= nil or newHook.queue ~= nil then
					newHook.queue = value
				end
				if newHook.next ~= nil then
					newHook.next = nil
				end
			else
				newHook = {
					memoizedState = currentHook.memoizedState,
					baseState = currentHook.baseState,
					baseQueue = currentHook.baseQueue,
					queue = currentHook.queue,
					next = nil,
				}
				newHook.alternate = currentHook
				currentHook.alternate = newHook
			end
		elseif enableAllocationTrims then
			local baseQueue = currentHook.baseQueue
			if baseQueue == nil then
				newHook = {
					memoizedState = currentHook.memoizedState,
					baseState = currentHook.baseState,
					queue = currentHook.queue,
					next = nil,
				}
			else
				newHook = {
					memoizedState = currentHook.memoizedState,
					baseState = currentHook.baseState,
					baseQueue = baseQueue,
					queue = currentHook.queue,
					next = nil,
				}
			end
		else
			newHook = {
				memoizedState = currentHook.memoizedState,

				baseState = currentHook.baseState,
				baseQueue = currentHook.baseQueue,
				queue = currentHook.queue,
				next = nil,
			}
		end

		if workInProgressHook == nil then
			workInProgressHook = newHook
			currentlyRenderingFiber.memoizedState = newHook
		else
			workInProgressHook.next = newHook
			workInProgressHook = newHook
		end
	end
	return workInProgressHook
end

function basicStateReducer(state, action)
	if type(action) == "function" then
		return action(state)
	end
	return action
end

function mountReducer(reducer, initialArg, init)
	local hook = mountWorkInProgressHook()

	local initialState = if init ~= nil then init(initialArg) else initialArg

	hook.baseState = initialState
	hook.memoizedState = hook.baseState

	local queue = {
		pending = nil,
		dispatch = nil,
		lastRenderedReducer = reducer,
		lastRenderedState = initialState,
	}
	hook.queue = queue

	local cRF = currentlyRenderingFiber

	local function dispatch(action, ...)
		dispatchAction(cRF, queue, action, ...)
	end
	queue.dispatch = dispatch

	return hook.memoizedState, dispatch
end

function updateReducer(reducer, initialArg, init)
	local hook = updateWorkInProgressHook()
	local queue = hook.queue

	assert(queue ~= nil, "Should have a queue. This is likely a bug in React. Please file an issue.")

	queue.lastRenderedReducer = reducer

	local current = currentHook

	local baseQueue = current.baseQueue

	local pendingQueue = queue.pending
	if pendingQueue ~= nil then
		if baseQueue ~= nil then
			local baseFirst = baseQueue.next
			local pendingFirst = pendingQueue.next
			baseQueue.next = pendingFirst
			pendingQueue.next = baseFirst
		end

		baseQueue = pendingQueue
		current.baseQueue = baseQueue
		queue.pending = nil
	end

	if baseQueue ~= nil then
		local first = baseQueue.next
		local newState = current.baseState

		local newBaseState
		local newBaseQueueFirst
		local newBaseQueueLast
		local update = first
		repeat
			local updateLane = update.lane

			if bit32.band(renderLanes, updateLane) ~= updateLane then
				local clone = {
					lane = updateLane,
					action = update.action,
					eagerReducer = update.eagerReducer,
					eagerState = update.eagerState,
					next = nil,
				}
				if newBaseQueueLast == nil then
					newBaseQueueLast = clone
					newBaseQueueFirst = newBaseQueueLast
					newBaseState = newState
				else
					newBaseQueueLast.next = clone
					newBaseQueueLast = newBaseQueueLast.next
				end

				currentlyRenderingFiber.lanes = mergeLanes(currentlyRenderingFiber.lanes, updateLane)
				markSkippedUpdateLanes(updateLane)
			else
				if newBaseQueueLast ~= nil then
					newBaseQueueLast.next = {
						lane = NoLane,
						action = update.action,
						eagerReducer = update.eagerReducer,
						eagerState = update.eagerState,
						next = nil,
					}

					newBaseQueueLast = newBaseQueueLast.next
				end

				if update.eagerReducer == reducer then
					newState = update.eagerState
				else
					local action = update.action
					newState = reducer(newState, action)
				end
			end
			update = update.next
		until update == nil or update == first

		if newBaseQueueLast == nil then
			newBaseState = newState
		else
			newBaseQueueLast.next = newBaseQueueFirst
		end

		if not is(newState, hook.memoizedState) then -- inferred equivalent call
			markWorkInProgressReceivedUpdate()
		end

		hook.memoizedState = newState
		hook.baseState = newBaseState
		hook.baseQueue = newBaseQueueLast

		queue.lastRenderedState = newState
	end

	local dispatch = queue.dispatch

	return hook.memoizedState, dispatch
end

function rerenderReducer(reducer, initialArg, init)
	local hook = updateWorkInProgressHook()
	local queue = hook.queue

	assert(queue ~= nil, "Should have a queue. This is likely a bug in React. Please file an issue.")

	queue.lastRenderedReducer = reducer

	local dispatch = queue.dispatch
	local lastRenderPhaseUpdate = queue.pending
	local newState = hook.memoizedState
	if lastRenderPhaseUpdate ~= nil then
		queue.pending = nil

		local firstRenderPhaseUpdate = lastRenderPhaseUpdate.next
		local update = firstRenderPhaseUpdate

		repeat
			newState = reducer(newState, update.action)
			update = update.next
		until update == firstRenderPhaseUpdate

		if not is(newState, hook.memoizedState) then -- inferred equivalent call
			markWorkInProgressReceivedUpdate()
		end

		hook.memoizedState = newState

		if hook.baseQueue == nil then
			hook.baseState = newState
		end

		queue.lastRenderedState = newState
	end

	return newState, dispatch
end

function readFromUnsubcribedMutableSource(root, source, getSnapshot)
	if __DEV__ then
		warnAboutMultipleRenderersDEV(source)
	end

	local getVersion = source._getVersion
	local version = getVersion(source._source)

	local v
	local workInProgressVersion = getWorkInProgressVersion(source)
	if workInProgressVersion ~= nil then
		v = workInProgressVersion == version
	else
		v = isSubsetOfLanes(renderLanes, root.mutableReadLanes)

		if v then
			setWorkInProgressVersion(source, version)
		end
	end

	if v then
		local snapshot = getSnapshot(source._source)
		if __DEV__ and type(snapshot) == "function" then
			console.error(
				"Mutable source should not return a function as the snapshot value. Functions may close over mutable values and cause tearing."
			)
		end

		return snapshot
	end

	markSourceAsDirty(source)

	error(
		Error.new(
			"Cannot read from mutable source during the current render without tearing. This is a bug in React. Please file an issue."
		)
	)
end

function useMutableSource(hook, source, getSnapshot, subscribe)
	local root = getWorkInProgressRoot()
	invariant(
		root ~= nil,
		"Expected a work-in-progress root. This is a bug in React. Please file an issue."
	)

	local getVersion = source._getVersion
	local version_ = getVersion(source._source)

	local dispatcher = ReactCurrentDispatcher.current

	assert(dispatcher ~= nil, "dispatcher was nil, this is a bug in React")

	local currentSnapshot, setSnapshot = dispatcher.useState(function()
		return readFromUnsubcribedMutableSource(root, source, getSnapshot)
	end)
	local snapshot = currentSnapshot

	local stateHook = workInProgressHook

	local memoizedState = hook.memoizedState
	if memoizedState.refs == nil then
		error(tostring(debug.traceback()))
	end
	local refs = memoizedState.refs
	local prevGetSnapshot = refs.getSnapshot
	local prevSource = memoizedState.source
	local prevSubscribe = memoizedState.subscribe

	local fiber = currentlyRenderingFiber

	hook.memoizedState = {
		refs = refs,
		source = source,
		subscribe = subscribe,
	}

	dispatcher.useEffect(function()
		refs.getSnapshot = getSnapshot

		refs.setSnapshot = setSnapshot

		if not is(version_, getVersion(source._source)) then -- inferred equivalent call
			local maybeNewSnapshot = getSnapshot(source._source)
			if __DEV__ and type(maybeNewSnapshot) == "function" then
				console.error(
					"Mutable source should not return a function as the snapshot value. Functions may close over mutable values and cause tearing."
				)
			end

			if not is(snapshot, maybeNewSnapshot) then -- inferred equivalent call
				setSnapshot(maybeNewSnapshot)

				local lane = requestUpdateLane(fiber)
				markRootMutableRead(root, lane)
			end

			markRootEntangled(root, root.mutableReadLanes)
		end
	end, { getSnapshot, source, subscribe })

	dispatcher.useEffect(function()
		local function handleChange()
			local latestGetSnapshot = refs.getSnapshot
			local latestSetSnapshot = refs.setSnapshot

			local ok, result = pcall(function()
				latestSetSnapshot(latestGetSnapshot(source._source))

				local lane = requestUpdateLane(fiber)

				markRootMutableRead(root, lane)
			end)

			if not ok then
				latestSetSnapshot(function()
					error(result)
				end)
			end
		end

		local unsubscribe = subscribe(source._source, handleChange)
		if __DEV__ and type(unsubscribe) ~= "function" then
			console.error("Mutable source subscribe function must return an unsubscribe function.")
		end

		return unsubscribe
	end, { source, subscribe })

	if not is(prevGetSnapshot, getSnapshot) or not is(prevSource, source) or not is(prevSubscribe, subscribe) then -- inferred equivalent call
		local newQueue = {
			pending = nil,
			dispatch = nil,
			lastRenderedReducer = basicStateReducer,
			lastRenderedState = snapshot,
		}

		local cRF = currentlyRenderingFiber

		setSnapshot = function(...)
			dispatchAction(cRF, newQueue, ...)
		end
		newQueue.dispatch = setSnapshot
		stateHook.queue = newQueue
		stateHook.baseQueue = nil
		snapshot = readFromUnsubcribedMutableSource(root, source, getSnapshot)
		stateHook.baseState = snapshot
		stateHook.memoizedState = stateHook.baseState
	end

	return snapshot
end

function mountMutableSource(source, getSnapshot, subscribe)
	local hook = mountWorkInProgressHook()
	hook.memoizedState = {
		refs = {
			getSnapshot = getSnapshot,
			setSnapshot = nil,
		},
		source = source,
		subscribe = subscribe,
	}
	return useMutableSource(hook, source, getSnapshot, subscribe)
end

function updateMutableSource(source, getSnapshot, subscribe)
	local hook = updateWorkInProgressHook()
	return useMutableSource(hook, source, getSnapshot, subscribe)
end

function mountState(initialState)
	local hook = mountWorkInProgressHook()
	if type(initialState) == "function" then
		initialState = initialState()
	end

	hook.baseState = initialState
	hook.memoizedState = hook.baseState
	local queue = {
		pending = nil,
		dispatch = nil,
		lastRenderedReducer = nil,
		lastRenderedState = initialState,
	}

	queue.lastRenderedReducer = basicStateReducer
	hook.queue = queue

	local cRF = currentlyRenderingFiber
	local function dispatch(action, ...)
		dispatchAction(cRF, queue, action, ...)
	end
	queue.dispatch = dispatch

	return hook.memoizedState, dispatch
end

function updateState(initialArg)
	return updateReducer(basicStateReducer, initialArg)
end

function rerenderState(initialArg)
	return rerenderReducer(basicStateReducer, initialArg)
end

local function reuseFunctionComponentUpdateQueue()
	local current = currentlyRenderingFiber.alternate
	local currentQueue = if current ~= nil then current.updateQueue else nil

	local componentUpdateQueue = if currentQueue ~= nil then currentQueue.alternate else nil

	if componentUpdateQueue ~= nil then
		local lastEffect = componentUpdateQueue.lastEffect
		lastStaleEffect = lastEffect
		nextStaleEffect = if lastEffect ~= nil then lastEffect.next else nil
		componentUpdateQueue.lastEffect = nil
		return componentUpdateQueue
	end
	nextStaleEffect = nil
	lastStaleEffect = nil
	local newQueue

	if currentQueue ~= nil then
		newQueue = {
			lastEffect = nil,
			alternate = currentQueue,
		}
		currentQueue.alternate = newQueue
	else
		newQueue = { lastEffect = nil }
	end

	return newQueue
end

local function pushEffect(tag, create, destroy, deps)
	if enableHookDoubleBuffering then
		local componentUpdateQueue = currentlyRenderingFiber.updateQueue
		if componentUpdateQueue == nil then
			componentUpdateQueue = reuseFunctionComponentUpdateQueue()
			currentlyRenderingFiber.updateQueue = componentUpdateQueue
		end
		local effect = nextStaleEffect
		if effect ~= nil then
			nextStaleEffect = if effect ~= lastStaleEffect then effect.next else nil
			effect.tag = tag
			effect.create = create

			if destroy ~= nil or effect.destroy ~= nil then
				effect.destroy = destroy
			end
			effect.deps = deps
		else
			effect = {
				tag = tag,
				create = create,
				destroy = destroy,
				deps = deps,
				next = nil,
			}
		end

		local lastEffect = componentUpdateQueue.lastEffect
		if lastEffect == nil then
			effect.next = effect
		else
			effect.next = lastEffect.next
			lastEffect.next = effect
		end
		componentUpdateQueue.lastEffect = effect
		return effect
	end
	local effect = {
		tag = tag,
		create = create,
		destroy = destroy,
		deps = deps,
		next = nil,
	}

	local componentUpdateQueue = currentlyRenderingFiber.updateQueue
	if componentUpdateQueue == nil then
		local componentUpdateQueue = { lastEffect = nil }
		currentlyRenderingFiber.updateQueue = componentUpdateQueue
		effect.next = effect
		componentUpdateQueue.lastEffect = effect
	else
		local lastEffect = componentUpdateQueue.lastEffect
		if lastEffect == nil then
			componentUpdateQueue.lastEffect = effect
			effect.next = effect
		else
			local firstEffect = lastEffect.next
			lastEffect.next = effect
			effect.next = firstEffect
			componentUpdateQueue.lastEffect = effect
		end
	end
	return effect
end

function mountBinding(initialValue)
	local hook = mountWorkInProgressHook()
	local value, updateValue = createBinding(initialValue)

	if enableAllocationTrims then
		hook.memoizedState = value
		hook.baseState = updateValue
	else
		hook.memoizedState = { value, updateValue }
	end
	return value, updateValue
end

function updateBinding(initialValue)
	local hook = updateWorkInProgressHook()
	if enableAllocationTrims then
		return hook.memoizedState, hook.baseState
	end
	return unpack(hook.memoizedState)
end

function mountRef(initialValue)
	local hook = mountWorkInProgressHook()

	local ref = createRef()
	ref.current = initialValue

	hook.memoizedState = ref
	return ref
end

function updateRef(_)
	local workInProgressHook = updateWorkInProgressHook()
	return workInProgressHook.memoizedState
end

local function mountEffectImpl(fiberFlags, hookFlags, create, deps) -- 4 equivalent calls inferred from this helper
	local hook = mountWorkInProgressHook()

	currentlyRenderingFiber.flags = bit32.bor(currentlyRenderingFiber.flags, fiberFlags)

	hook.memoizedState = pushEffect(bit32.bor(HookHasEffect, hookFlags), create, nil, deps)
end

function updateEffectImpl(fiberFlags, hookFlags, create, deps)
	local hook = updateWorkInProgressHook()

	local destroy

	if currentHook ~= nil then
		local prevEffect = currentHook.memoizedState
		destroy = prevEffect.destroy
		if deps ~= nil and areHookInputsEqual(deps, prevEffect.deps) then
			hook.memoizedState = pushEffect(hookFlags, create, destroy, deps)
			return
		end
	end

	currentlyRenderingFiber.flags = bit32.bor(currentlyRenderingFiber.flags, fiberFlags)

	hook.memoizedState = pushEffect(bit32.bor(HookHasEffect, hookFlags), create, destroy, deps)
end

local function mountEffect(create, deps)
	if __DEV__ and (type(_G.jest) ~= "nil" or ReactGlobals.__TESTEZ_RUNNING_TEST__) then
		warnIfNotCurrentlyActingEffectsInDEV(currentlyRenderingFiber)
	end

	if __DEV__ and enableDoubleInvokingEffects then
		mountEffectImpl(bit32.bor(MountPassiveDevEffect, PassiveEffect, PassiveStaticEffect), HookPassive, create, deps) -- inferred equivalent call
	else
		mountEffectImpl(bit32.bor(PassiveEffect, PassiveStaticEffect), HookPassive, create, deps) -- inferred equivalent call
	end
end

local function updateEffect(create, deps)
	if __DEV__ and (type(_G.jest) ~= "nil" or ReactGlobals.__TESTEZ_RUNNING_TEST__) then
		warnIfNotCurrentlyActingEffectsInDEV(currentlyRenderingFiber)
	end

	updateEffectImpl(PassiveEffect, HookPassive, create, deps)
end

local function mountLayoutEffect(create, deps)
	if __DEV__ and enableDoubleInvokingEffects then
		mountEffectImpl(bit32.bor(MountLayoutDevEffect, UpdateEffect), HookLayout, create, deps) -- inferred equivalent call
	else
		mountEffectImpl(UpdateEffect, HookLayout, create, deps) -- inferred equivalent call
	end
end

local function updateLayoutEffect(create, deps)
	updateEffectImpl(UpdateEffect, HookLayout, create, deps)
end

function imperativeHandleEffect(create, ref)
	if ref ~= nil and type(ref) == "function" then
		local inst = create()
		ref(inst)
		return function()
			return ref(nil)
		end
	end
	if ref ~= nil then
		if __DEV__ and (getmetatable(ref) == nil or #Object.keys(ref) ~= 0) then
			console.error(
				"Expected useImperativeHandle() first argument to either be a ref callback or React.createRef() object. Instead received: %s.",
				"an object with keys {" .. Array.join(Object.keys(ref), ", ") .. "}"
			)
		end

		ref.current = create()

		return function()
			ref.current = nil
		end
	end

	return nil
end

function mountImperativeHandle(ref, create, deps)
	if __DEV__ and type(create) ~= "function" then
		console.error(
			"Expected useImperativeHandle() second argument to be a function that creates a handle. Instead received: %s.",
			if create ~= nil then type(create) else "nil"
		)
	end

	local effectDeps = if deps ~= nil then Array.concat(deps, { ref }) else nil

	if __DEV__ and enableDoubleInvokingEffects then
		return mountEffectImpl(
			bit32.bor(MountLayoutDevEffect, UpdateEffect),
			HookLayout,
			function()
				return imperativeHandleEffect(create, ref)
			end,
			effectDeps
		)
	end

	return mountEffectImpl(UpdateEffect, HookLayout, function()
		return imperativeHandleEffect(create, ref)
	end, effectDeps)
end

function updateImperativeHandle(ref, create, deps)
	if __DEV__ and type(create) ~= "function" then
		local errorArg = "nil"
		if create then
			errorArg = type(create)
		end
		console.error(
			"Expected useImperativeHandle() second argument to be a function that creates a handle. Instead received: %s.",
			errorArg
		)
	end

	local effectDeps
	if deps ~= nil then
		effectDeps = table.clone(deps)
		table.insert(effectDeps, ref)
	end

	return updateEffectImpl(UpdateEffect, HookLayout, function()
		return imperativeHandleEffect(create, ref)
	end, effectDeps)
end

function mountDebugValue(_, _) end

local updateDebugValue = mountDebugValue

function mountCallback(callback, deps)
	local hook = mountWorkInProgressHook()

	if enableAllocationTrims then
		hook.memoizedState = callback
		hook.baseState = deps
	else
		hook.memoizedState = { callback, deps }
	end
	return callback
end

function updateCallback(callback, deps)
	local hook = updateWorkInProgressHook()

	if enableAllocationTrims then
		if deps ~= nil and areHookInputsEqual(deps, hook.baseState) then
			return hook.memoizedState
		end

		hook.memoizedState = callback
		hook.baseState = deps
		return callback
	end
	local prevState = hook.memoizedState
	if prevState ~= nil and deps ~= nil and areHookInputsEqual(deps, prevState[2]) then
		return prevState[1]
	end

	hook.memoizedState = { callback, deps }
	return callback
end

function mountMemo(nextCreate, deps)
	local hook = mountWorkInProgressHook()

	if enableAllocationTrims then
		local nextValue = MemoValues.pack(nextCreate())
		hook.memoizedState = nextValue
		hook.baseState = deps
		return MemoValues.unpack(nextValue)
	end

	local nextValue = { nextCreate() }
	hook.memoizedState = { nextValue, deps }
	return unpack(nextValue)
end

function updateMemo(nextCreate, deps)
	local hook = updateWorkInProgressHook()

	if enableAllocationTrims then
		if deps ~= nil and areHookInputsEqual(deps, hook.baseState) then
			return MemoValues.unpack(hook.memoizedState)
		end

		local nextValue = MemoValues.pack(nextCreate())
		hook.memoizedState = nextValue
		hook.baseState = deps
		return MemoValues.unpack(nextValue)
	end
	local prevState = hook.memoizedState
	if prevState ~= nil and deps ~= nil and areHookInputsEqual(deps, prevState[2]) then
		return unpack(prevState[1])
	end

	local nextValue = { nextCreate() }
	hook.memoizedState = { nextValue, deps }
	return unpack(nextValue)
end

function exports.getIsUpdatingOpaqueValueInRenderPhaseInDEV(): boolean?
	if __DEV__ then
		return false
	end
	return nil
end

function mountOpaqueIdentifier()
	local makeId
	if __DEV__ then
		console.warn("!!! unimplemented: warnOnOpaqueIdentifierAccessInDEV")
	else
		makeId = makeClientId
	end

	if getIsHydrating() then
		unimplemented("ReactFiberHooks: getIsHydrating() true") -- inferred equivalent call
		return nil
	end

	local id = makeId()
	mountState(id)
	return id
end

function updateOpaqueIdentifier()
	local result = updateState(nil)
	return result
end

function rerenderOpaqueIdentifier()
	local result = rerenderState(nil)
	return result
end

function dispatchAction(fiber, queue, action, ...)
	if __DEV__ then
		local childrenLength = select("#", ...)
		local extraArg
		if childrenLength == 1 then
			extraArg = select(1, ...)
		end
		if type(extraArg) == "function" then
			console.error(
				"State updates from the useState() and useReducer() Hooks don't support the second callback argument. To execute a side effect after rendering, declare it in the component body with useEffect()."
			)
		end
	end

	local eventTime = requestEventTime()
	local lane = requestUpdateLane(fiber)

	local update = {
		lane = lane,
		action = action,
		eagerReducer = nil,
		eagerState = nil,
		next = nil,
	}

	local pending = queue.pending
	if pending == nil then
		update.next = update
	else
		update.next = pending.next
		pending.next = update
	end
	queue.pending = update

	local alternate = fiber.alternate

	if fiber == currentlyRenderingFiber or alternate ~= nil and alternate == currentlyRenderingFiber then
		didScheduleRenderPhaseUpdate = true
		didScheduleRenderPhaseUpdateDuringThisPass = true
	else
		if fiber.lanes == NoLanes and (alternate == nil or alternate.lanes == NoLanes) then
			local lastRenderedReducer = queue.lastRenderedReducer
			if lastRenderedReducer ~= nil then
				local prevDispatcher
				if __DEV__ then
					prevDispatcher = ReactCurrentDispatcher.current
					ReactCurrentDispatcher.current = current2
				end

				local currentState = queue.lastRenderedState

				local ok, eagerState = pcall(lastRenderedReducer, currentState, action)

				if ok then
					update.eagerReducer = lastRenderedReducer
					update.eagerState = eagerState
				end

				if __DEV__ then
					ReactCurrentDispatcher.current = prevDispatcher
				end

				if ReactFeatureFlags.fixEagerReducerError then
					if ok and is(eagerState, currentState) then -- inferred equivalent call
						if pending == nil then
							queue.pending = nil
						else
							pending.next = update.next
							queue.pending = pending
						end

						return
					end
				elseif is(eagerState, currentState) then -- inferred equivalent call
					if pending == nil then
						queue.pending = nil
					else
						pending.next = update.next
						queue.pending = pending
					end

					return
				end
			end
		end

		if __DEV__ and (type(_G.jest) ~= "nil" or ReactGlobals.__TESTEZ_RUNNING_TEST__) then
			warnIfNotScopedWithMatchingAct(fiber)
			warnIfNotCurrentlyActingUpdatesInDEV(fiber)
		end

		scheduleUpdateOnFiber(fiber, lane, eventTime)
	end

	if __DEV__ and enableDebugTracing and bit32.band(fiber.mode, DebugTracingMode) ~= 0 then
		logStateUpdateScheduled(getComponentName(fiber.type) or "Unknown", lane, action)
	end

	if enableSchedulingProfiler then
		markStateUpdateScheduled(fiber, lane)
	end
end

local ContextOnlyDispatcher = {
	readContext = readContext,
	useCallback = throwInvalidHookError,
	useContext = throwInvalidHookError,
	useEffect = throwInvalidHookError,
	useImperativeHandle = throwInvalidHookError,
	useLayoutEffect = throwInvalidHookError,
	useMemo = throwInvalidHookError,
	useReducer = throwInvalidHookError,
	useRef = throwInvalidHookError,
	useBinding = throwInvalidHookError,
	useState = throwInvalidHookError,
	useDebugValue = throwInvalidHookError,
	useMutableSource = throwInvalidHookError,
	useOpaqueIdentifier = throwInvalidHookError,
	unstable_isNewReconciler = enableNewReconciler,
}
exports.ContextOnlyDispatcher = ContextOnlyDispatcher

local HooksDispatcherOnMount = {
	readContext = readContext,
	useCallback = mountCallback,
	useContext = readContext,
	useEffect = mountEffect,
	useImperativeHandle = mountImperativeHandle,
	useLayoutEffect = mountLayoutEffect,
	useMemo = mountMemo,
	useReducer = mountReducer,
	useRef = mountRef,
	useBinding = mountBinding,
	useState = mountState,
	useDebugValue = mountDebugValue,

	useMutableSource = mountMutableSource,
	useOpaqueIdentifier = mountOpaqueIdentifier,

	unstable_isNewReconciler = enableNewReconciler,
}

local HooksDispatcherOnUpdate = {
	readContext = readContext,
	useCallback = updateCallback,
	useContext = readContext,
	useEffect = updateEffect,
	useImperativeHandle = updateImperativeHandle,
	useLayoutEffect = updateLayoutEffect,
	useMemo = updateMemo,
	useReducer = updateReducer,
	useRef = updateRef,
	useBinding = updateBinding,
	useState = updateState,
	useDebugValue = updateDebugValue,
	useMutableSource = updateMutableSource,
	useOpaqueIdentifier = updateOpaqueIdentifier,

	unstable_isNewReconciler = enableNewReconciler,
}

local HooksDispatcherOnRerender = {
	readContext = readContext,
	useCallback = updateCallback,
	useContext = readContext,
	useEffect = updateEffect,
	useImperativeHandle = updateImperativeHandle,
	useLayoutEffect = updateLayoutEffect,
	useMemo = updateMemo,
	useReducer = rerenderReducer,
	useRef = updateRef,
	useBinding = updateBinding,
	useState = rerenderState,
	useDebugValue = updateDebugValue,
	useMutableSource = updateMutableSource,
	useOpaqueIdentifier = rerenderOpaqueIdentifier,

	unstable_isNewReconciler = enableNewReconciler,
}

if __DEV__ then
	local function warnInvalidContextAccess() -- 3 equivalent calls inferred from this helper
		console.error(
			"Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo()."
		)
	end

	local function restoreDispatcherAndReturn(prevDispatcher, ok: boolean, ...)
		ReactCurrentDispatcher.current = prevDispatcher
		if not ok then
			error((...))
		end
		return ...
	end

	local function warnInvalidHookAccess() -- 39 equivalent calls inferred from this helper
		console.error(
			"Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks"
		)
	end

	HooksDispatcherOnMountInDEV = {
		readContext = function(a, b)
			return readContext(a, b)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			mountHookTypesDev() -- inferred equivalent call
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(mountMemo, create, deps)
				)
			end
			local results = { pcall(mountMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end

			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			mountHookTypesDev() -- inferred equivalent call
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV
			local ok, result, setResult = pcall(mountReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			mountHookTypesDev() -- inferred equivalent call
			return mountRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			mountHookTypesDev() -- inferred equivalent call
			return mountBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			mountHookTypesDev() -- inferred equivalent call
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV

			local ok, result, setResult = pcall(mountState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			mountHookTypesDev() -- inferred equivalent call
			return mountDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			mountHookTypesDev() -- inferred equivalent call
			return mountMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			mountHookTypesDev() -- inferred equivalent call
			return mountOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}

	HooksDispatcherOnMountWithHookTypesInDEV = {
		readContext = function(a, b)
			return readContext(a, b)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			updateHookTypesDev()
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			updateHookTypesDev()
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			updateHookTypesDev()
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			updateHookTypesDev()
			return mountImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			updateHookTypesDev()
			return mountLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(mountMemo, create, deps)
				)
			end
			local results = { pcall(mountMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end
			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV
			local ok, result, setResult = pcall(mountReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			updateHookTypesDev()
			return mountRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			updateHookTypesDev()
			return mountBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV

			local ok, result, setResult = pcall(mountState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			updateHookTypesDev()
			return mountMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			updateHookTypesDev()
			return mountOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}

	HooksDispatcherOnUpdateInDEV = {
		readContext = function(a, b)
			return readContext(a, b)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			updateHookTypesDev()
			return updateCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			updateHookTypesDev()
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			updateHookTypesDev()
			return updateEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			updateHookTypesDev()
			return updateImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			updateHookTypesDev()
			return updateLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(updateMemo, create, deps)
				)
			end
			local results = { pcall(updateMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end
			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2
			local ok, result, setResult = pcall(updateReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			updateHookTypesDev()
			return updateRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			updateHookTypesDev()
			return updateBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			local ok, result, setResult = pcall(updateState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			updateHookTypesDev()
			return updateDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			updateHookTypesDev()
			return updateMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			updateHookTypesDev()
			return updateOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}

	HooksDispatcherOnRerenderInDEV = {
		readContext = function(a, b)
			return readContext(a, b)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			updateHookTypesDev()
			return updateCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			updateHookTypesDev()
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			updateHookTypesDev()
			return updateEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			updateHookTypesDev()
			return updateImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			updateHookTypesDev()
			return updateLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current3

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(updateMemo, create, deps)
				)
			end
			local results = { pcall(updateMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end
			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current3

			local ok, result, setResult = pcall(rerenderReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			updateHookTypesDev()
			return updateRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			updateHookTypesDev()
			return updateBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current3

			local ok, result, setResult = pcall(rerenderState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			updateHookTypesDev()
			return updateDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			updateHookTypesDev()
			return updateMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			updateHookTypesDev()
			return rerenderOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}

	InvalidNestedHooksDispatcherOnMountInDEV = {
		readContext = function(context, observedBits)
			warnInvalidContextAccess() -- inferred equivalent call

			return readContext(context, observedBits)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(mountMemo, create, deps)
				)
			end
			local results = { pcall(mountMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end
			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV
			local ok, result, setResult = pcall(mountReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = InvalidNestedHooksDispatcherOnMountInDEV

			local ok, result, setResult = pcall(mountState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			warnInvalidHookAccess() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}

	current2 = {
		readContext = function(context, observedBits)
			warnInvalidContextAccess() -- inferred equivalent call

			return readContext(context, observedBits)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return mountCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(updateMemo, create, deps)
				)
			end
			local results = { pcall(updateMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end
			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2
			local ok, result, setResult = pcall(updateReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher

			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			local ok, result, setResult = pcall(updateState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}

	current3 = {
		readContext = function(context, observedBits)
			warnInvalidContextAccess() -- inferred equivalent call

			return readContext(context, observedBits)
		end,
		useCallback = function(callback, deps)
			currentHookNameInDev = "useCallback"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateCallback(callback, deps)
		end,
		useContext = function(context, observedBits)
			currentHookNameInDev = "useContext"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return readContext(context, observedBits)
		end,
		useEffect = function(create, deps)
			currentHookNameInDev = "useEffect"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateEffect(create, deps)
		end,
		useImperativeHandle = function(ref, create, deps)
			currentHookNameInDev = "useImperativeHandle"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateImperativeHandle(ref, create, deps)
		end,
		useLayoutEffect = function(create, deps)
			currentHookNameInDev = "useLayoutEffect"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateLayoutEffect(create, deps)
		end,

		useMemo = function(create, deps)
			currentHookNameInDev = "useMemo"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			if enableAllocationTrims then
				return restoreDispatcherAndReturn(
					prevDispatcher,
					pcall(updateMemo, create, deps)
				)
			end
			local results = { pcall(updateMemo, create, deps) }
			ReactCurrentDispatcher.current = prevDispatcher
			if not results[1] then
				error(results[2])
			end
			return unpack(results, 2)
		end,

		useReducer = function(reducer, initialArg, init)
			currentHookNameInDev = "useReducer"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			local ok, result, setResult = pcall(rerenderReducer, reducer, initialArg, init)

			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useRef = function(initialValue)
			currentHookNameInDev = "useRef"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateRef(initialValue)
		end,

		useBinding = function(initialValue)
			currentHookNameInDev = "useBinding"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateBinding(initialValue)
		end,
		useState = function(initialState)
			currentHookNameInDev = "useState"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			local prevDispatcher = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current2

			local ok, result, setResult = pcall(rerenderState, initialState)
			ReactCurrentDispatcher.current = prevDispatcher
			if not ok then
				error(result)
			end

			return result, setResult
		end,
		useDebugValue = function(value, formatterFn)
			currentHookNameInDev = "useDebugValue"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateDebugValue(value, formatterFn)
		end,

		useMutableSource = function(source, getSnapshot, subscribe)
			currentHookNameInDev = "useMutableSource"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return updateMutableSource(source, getSnapshot, subscribe)
		end,
		useOpaqueIdentifier = function()
			currentHookNameInDev = "useOpaqueIdentifier"
			warnInvalidHookAccess() -- inferred equivalent call
			updateHookTypesDev()
			return rerenderOpaqueIdentifier()
		end,

		unstable_isNewReconciler = enableNewReconciler,
	}
end

function exports.renderWithHooks(current, workInProgress, Component, props, secondArg, nextRenderLanes)
	renderLanes = nextRenderLanes
	currentlyRenderingFiber = workInProgress

	if __DEV__ then
		hookTypesDev = if current ~= nil then current._debugHookTypes else nil

		hookTypesUpdateIndexDev = 0
	end

	if ReactFeatureFlags.enableWorkLoopTrims then
		if workInProgress.memoizedState ~= nil then
			workInProgress.memoizedState = nil
		end
		if workInProgress.updateQueue ~= nil then
			workInProgress.updateQueue = nil
		end
	else
		workInProgress.memoizedState = nil

		workInProgress.updateQueue = nil
	end
	workInProgress.lanes = NoLanes

	if __DEV__ then
		if current ~= nil and current.memoizedState ~= nil then
			ReactCurrentDispatcher.current = HooksDispatcherOnUpdateInDEV
		elseif hookTypesDev ~= nil then
			ReactCurrentDispatcher.current = HooksDispatcherOnMountWithHookTypesInDEV
		else
			ReactCurrentDispatcher.current = HooksDispatcherOnMountInDEV
		end
	else
		ReactCurrentDispatcher.current = (current == nil or current.memoizedState == nil) and HooksDispatcherOnMount
			or HooksDispatcherOnUpdate
	end

	local children = Component(props, secondArg)

	if didScheduleRenderPhaseUpdateDuringThisPass then
		local numberOfReRenders = 0
		repeat
			didScheduleRenderPhaseUpdateDuringThisPass = false

			if numberOfReRenders >= 25 then
				error(
					Error.new(
						"Too many re-renders. React limits the number of renders to prevent an infinite loop."
					)
				)
			end

			numberOfReRenders += 1

			currentHook = nil
			workInProgressHook = nil

			workInProgress.updateQueue = nil

			if __DEV__ then
				hookTypesUpdateIndexDev = 0
			end

			ReactCurrentDispatcher.current = __DEV__ and HooksDispatcherOnRerenderInDEV or HooksDispatcherOnRerender

			children = Component(props, secondArg)
		until not didScheduleRenderPhaseUpdateDuringThisPass
	end

	ReactCurrentDispatcher.current = ContextOnlyDispatcher

	if __DEV__ then
		workInProgress._debugHookTypes = hookTypesDev
	end

	local didRenderTooFewHooks = currentHook ~= nil and currentHook.next ~= nil

	renderLanes = NoLanes
	currentlyRenderingFiber = nil

	currentHook = nil
	workInProgressHook = nil
	if enableHookDoubleBuffering then
		nextStaleEffect = nil
		lastStaleEffect = nil
	end

	if __DEV__ then
		currentHookNameInDev = nil
		hookTypesDev = nil
		hookTypesUpdateIndexDev = 0
	end

	didScheduleRenderPhaseUpdate = false

	if didRenderTooFewHooks then
		local childrenName = "unknown"
		if children and children.type then
			childrenName = getComponentName(children.type) or childrenName
		end
		error(
			Error.new(
				"Rendered fewer hooks than expected. This may be caused by an accidental "
					.. "early return statement. Inside '" .. childrenName .. "'"
			)
		)
	end

	return children
end

return exports