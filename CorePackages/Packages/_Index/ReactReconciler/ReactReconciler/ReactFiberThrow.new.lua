-- 9 of 10 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object

local console = require(Package.Shared).console

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactCapturedValue = require(script.Parent.ReactCapturedValue)

local ReactUpdateQueuenew = require(script.Parent["ReactUpdateQueue.new"])

local Shared = require(Package.Shared)

local ReactFiberSuspenseContextnew = require(script.Parent["ReactFiberSuspenseContext.new"])

local getComponentName = require(Package.Shared).getComponentName

local ReactWorkTags = require(script.Parent.ReactWorkTags)
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local IncompleteClassComponent = ReactWorkTags.IncompleteClassComponent

local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local DidCapture = ReactFiberFlags.DidCapture
local Incomplete = ReactFiberFlags.Incomplete
local NoFlags = ReactFiberFlags.NoFlags
local ShouldCapture = ReactFiberFlags.ShouldCapture
local LifecycleEffectMask = ReactFiberFlags.LifecycleEffectMask
local ForceUpdateForLegacySuspense = ReactFiberFlags.ForceUpdateForLegacySuspense

local shouldCaptureSuspense = require(script.Parent["ReactFiberSuspenseComponent.new"]).shouldCaptureSuspense
local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local NoMode = ReactTypeOfMode.NoMode
local BlockingMode = ReactTypeOfMode.BlockingMode
local DebugTracingMode = ReactTypeOfMode.DebugTracingMode
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableDebugTracing = ReactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = ReactFeatureFlags.enableSchedulingProfiler
local createCapturedValue = require(script.Parent.ReactCapturedValue).createCapturedValue

local enqueueCapturedUpdate = ReactUpdateQueuenew.enqueueCapturedUpdate
local createUpdate = ReactUpdateQueuenew.createUpdate
local CaptureUpdate = ReactUpdateQueuenew.CaptureUpdate
local ForceUpdate = ReactUpdateQueuenew.ForceUpdate
local enqueueUpdate = ReactUpdateQueuenew.enqueueUpdate
local markFailedErrorBoundaryForHotReloading = require(script.Parent["ReactFiberHotReloading.new"]).markFailedErrorBoundaryForHotReloading

local hasSuspenseContext = ReactFiberSuspenseContextnew.hasSuspenseContext

local InvisibleParentSuspenseContext = ReactFiberSuspenseContextnew.InvisibleParentSuspenseContext
local suspenseStackCursor = ReactFiberSuspenseContextnew.suspenseStackCursor

local ReactFiberWorkLoop
local markLegacyErrorBoundaryAsFailedRef, isAlreadyFailedLegacyErrorBoundaryRef
local pingSuspendedRootRef

local function markLegacyErrorBoundaryAsFailed(...)
	if not markLegacyErrorBoundaryAsFailedRef then
		ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
		markLegacyErrorBoundaryAsFailedRef = ReactFiberWorkLoop.markLegacyErrorBoundaryAsFailed
	end
	return markLegacyErrorBoundaryAsFailedRef(...)
end

local function fn(...)
	if ReactFiberWorkLoop == nil then
		ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
	end
	pingSuspendedRootRef = ReactFiberWorkLoop.pingSuspendedRoot
	return pingSuspendedRootRef(...)
end
local function isAlreadyFailedLegacyErrorBoundary(...)
	if ReactFiberWorkLoop == nil then
		ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
	end
	isAlreadyFailedLegacyErrorBoundaryRef = ReactFiberWorkLoop.isAlreadyFailedLegacyErrorBoundary
	return isAlreadyFailedLegacyErrorBoundaryRef(...)
end

local logCapturedError = require(script.Parent.ReactFiberErrorLogger).logCapturedError
local logComponentSuspended = require(script.Parent.DebugTracing).logComponentSuspended

local markComponentSuspended = require(script.Parent.SchedulingProfiler).markComponentSuspended

local SyncLane = ReactFiberLane.SyncLane
local NoTimestamp = ReactFiberLane.NoTimestamp
local includesSomeLane = ReactFiberLane.includesSomeLane
local mergeLanes = ReactFiberLane.mergeLanes
local pickArbitraryLane = ReactFiberLane.pickArbitraryLane

function createRootErrorUpdate(fiber, errorInfo, lane, onUncaughtError)
	local update = createUpdate(NoTimestamp, lane)

	update.tag = CaptureUpdate

	update.payload = { element = Object.None }
	local _error = errorInfo.value
	function update.callback()
		if onUncaughtError ~= nil then
			onUncaughtError(_error)
		end
		logCapturedError(fiber, errorInfo)
	end
	return update
end

function createClassErrorUpdate(fiber, errorInfo, lane)
	local update = createUpdate(NoTimestamp, lane)
	update.tag = CaptureUpdate
	local getDerivedStateFromError = fiber.type.getDerivedStateFromError
	if typeof(getDerivedStateFromError) == "function" then
		local error_ = errorInfo.value
		function update.payload()
			logCapturedError(fiber, errorInfo)
			return getDerivedStateFromError(error_)
		end
	end

	local inst = fiber.stateNode
	if inst ~= nil and typeof(inst.componentDidCatch) == "function" then
		function update.callback()
			if ReactGlobals.__DEV__ then
				markFailedErrorBoundaryForHotReloading(fiber)
			end
			if typeof(getDerivedStateFromError) ~= "function" then
				markLegacyErrorBoundaryAsFailed(inst)

				logCapturedError(fiber, errorInfo)
			end
			local error_ = errorInfo.value
			local stack = errorInfo.stack

			inst:componentDidCatch(error_, {
				componentStack = stack or "",
			})
			if
				ReactGlobals.__DEV__
				and typeof(getDerivedStateFromError) ~= "function"
				and not includesSomeLane(fiber.lanes, SyncLane)
			then
				console.error(
					"%s: Error boundaries should implement getDerivedStateFromError(). In that method, return a state update to display an error message or fallback UI.",
					getComponentName(fiber.type) or "Unknown"
				)
			end
		end
	elseif ReactGlobals.__DEV__ then
		function update.callback()
			markFailedErrorBoundaryForHotReloading(fiber)
		end
	end
	return update
end

local function attachPingListener(root, wakeable, lanes)
	local pingCache = root.pingCache
	local threadIDs

	if pingCache == nil then
		threadIDs = {}
		root.pingCache = { [wakeable] = threadIDs }
		local pingCache = root.pingCache
	else
		threadIDs = pingCache[wakeable]

		if threadIDs == nil then
			threadIDs = {}
			pingCache[wakeable] = threadIDs
		end
	end

	if not threadIDs[lanes] then
		threadIDs[lanes] = true
		local function ping()
			return fn(root, wakeable, lanes)
		end
		wakeable:andThen(ping, ping)
	end
end

function throwException(root, returnFiber, sourceFiber, value, rootRenderLanes, onUncaughtError, renderDidError)
	sourceFiber.flags = bit32.bor(sourceFiber.flags, Incomplete)

	if value ~= nil and typeof(value) == "table" and typeof(value.andThen) == "function" then
		local wakeable = value

		if ReactGlobals.__DEV__ and enableDebugTracing and bit32.band(sourceFiber.mode, DebugTracingMode) ~= 0 then
			logComponentSuspended(getComponentName(sourceFiber.type) or "Unknown", wakeable)
		end

		if enableSchedulingProfiler then
			markComponentSuspended(sourceFiber, wakeable)
		end

		if bit32.band(sourceFiber.mode, BlockingMode) == NoMode then
			local currentSource = sourceFiber.alternate
			if currentSource then
				sourceFiber.updateQueue = currentSource.updateQueue
				sourceFiber.memoizedState = currentSource.memoizedState
				sourceFiber.lanes = currentSource.lanes
			else
				sourceFiber.updateQueue = nil
				sourceFiber.memoizedState = nil
			end
		end

		local hasInvisibleParentBoundary = hasSuspenseContext(
			suspenseStackCursor.current,
			InvisibleParentSuspenseContext
		)

		local workInProgress = returnFiber

		repeat
			if
				workInProgress.tag == SuspenseComponent
				and shouldCaptureSuspense(workInProgress, hasInvisibleParentBoundary)
			then
				local wakeables = workInProgress.updateQueue
				if wakeables == nil then
					workInProgress.updateQueue = { [wakeable] = true }
				else
					wakeables[wakeable] = true
				end

				if bit32.band(workInProgress.mode, BlockingMode) == NoMode then
					workInProgress.flags = bit32.bor(workInProgress.flags, DidCapture)
					sourceFiber.flags = bit32.bor(sourceFiber.flags, ForceUpdateForLegacySuspense)

					sourceFiber.flags = bit32.band(
						sourceFiber.flags,
						bit32.bnot(bit32.bor(LifecycleEffectMask, Incomplete))
					)

					if sourceFiber.tag == ClassComponent then
						local currentSourceFiber = sourceFiber.alternate
						if currentSourceFiber == nil then
							sourceFiber.tag = IncompleteClassComponent
						else
							local update = createUpdate(NoTimestamp, SyncLane)
							update.tag = ForceUpdate
							enqueueUpdate(sourceFiber, update)
						end
					end

					sourceFiber.lanes = mergeLanes(sourceFiber.lanes, SyncLane)

					return
				end

				attachPingListener(root, wakeable, rootRenderLanes)

				workInProgress.flags = bit32.bor(workInProgress.flags, ShouldCapture)
				workInProgress.lanes = rootRenderLanes

				return
			end

			workInProgress = workInProgress.return_
		until workInProgress == nil

		value = (getComponentName(sourceFiber.type) or "A React component")
			.. " suspended while rendering, but no fallback UI was specified.\n"
			.. "\n"
			.. "Add a <Suspense fallback=...> component higher in the tree to "
			.. "provide a loading indicator or placeholder to display."
	end

	renderDidError()

	value = createCapturedValue(value, sourceFiber)
	local workInProgress = returnFiber
	repeat
		if workInProgress.tag == HostRoot then
			workInProgress.flags = bit32.bor(workInProgress.flags, ShouldCapture)
			local lane = pickArbitraryLane(rootRenderLanes)
			workInProgress.lanes = mergeLanes(workInProgress.lanes, lane)

			local update = createRootErrorUpdate(workInProgress, value, lane, onUncaughtError)
			enqueueCapturedUpdate(workInProgress, update)
			return
		elseif workInProgress.tag == ClassComponent then
			local ctor = workInProgress.type
			local instance = workInProgress.stateNode

			if
				bit32.band(workInProgress.flags, DidCapture) == NoFlags
				and (
					typeof(ctor.getDerivedStateFromError) == "function"
					or instance ~= nil
						and typeof(instance.componentDidCatch) == "function"
						and not isAlreadyFailedLegacyErrorBoundary(instance)
				)
			then
				workInProgress.flags = bit32.bor(workInProgress.flags, ShouldCapture)
				local lane = pickArbitraryLane(rootRenderLanes)
				workInProgress.lanes = mergeLanes(workInProgress.lanes, lane)

				local update = createClassErrorUpdate(workInProgress, value, lane)
				enqueueCapturedUpdate(workInProgress, update)
				return
			end
		end
		workInProgress = workInProgress.return_
	until workInProgress == nil
end

return {
	throwException = throwException,
	createRootErrorUpdate = createRootErrorUpdate,
	createClassErrorUpdate = createClassErrorUpdate,
}