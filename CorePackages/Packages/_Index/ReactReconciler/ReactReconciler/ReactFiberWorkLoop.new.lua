-- 108 of 109 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)

local console = require(Package.Shared).console
local LuauPolyfill = require(Package.LuauPolyfill)
local Set = LuauPolyfill.Set

local __DEV__ = ReactGlobals.__DEV__
local __YOLO__ = ReactGlobals.__YOLO__

local exports = {}

require(Package.Shared)

require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local Scheduler = require(Package.Scheduler)

require(script.Parent["ReactFiberSuspenseComponent.new"])

local ReactFiberStacknew = require(script.Parent["ReactFiberStack.new"])

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local enableDebugTracing = ReactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = ReactFeatureFlags.enableSchedulingProfiler
local skipUnmountedBoundaries = ReactFeatureFlags.skipUnmountedBoundaries
local enableDoubleInvokingEffects = ReactFeatureFlags.enableDoubleInvokingEffects
local deletedTreeCleanUpLevel = ReactFeatureFlags.deletedTreeCleanUpLevel
local enableNewTreeCleanupPath = ReactFeatureFlags.enableNewTreeCleanupPath
local Shared = require(Package.Shared)

local describeError = require(Package.Shared).describeError
local ReactSharedInternals = Shared.ReactSharedInternals
local invariant = Shared.invariant

local SchedulerWithReactIntegrationnew = require(script.Parent["SchedulerWithReactIntegration.new"])
local scheduleCallback = SchedulerWithReactIntegrationnew.scheduleCallback
local cancelCallback = SchedulerWithReactIntegrationnew.cancelCallback
local getCurrentPriorityLevel = SchedulerWithReactIntegrationnew.getCurrentPriorityLevel
local runWithPriority = SchedulerWithReactIntegrationnew.runWithPriority
local shouldYield = SchedulerWithReactIntegrationnew.shouldYield
local requestPaint = SchedulerWithReactIntegrationnew.requestPaint
local now = SchedulerWithReactIntegrationnew.now
local NoSchedulerPriority = SchedulerWithReactIntegrationnew.NoPriority
local ImmediateSchedulerPriority = SchedulerWithReactIntegrationnew.ImmediatePriority
local UserBlockingSchedulerPriority = SchedulerWithReactIntegrationnew.UserBlockingPriority
local NormalSchedulerPriority = SchedulerWithReactIntegrationnew.NormalPriority
local flushSyncCallbackQueue = SchedulerWithReactIntegrationnew.flushSyncCallbackQueue
local scheduleSyncCallback = SchedulerWithReactIntegrationnew.scheduleSyncCallback

local DebugTracing = require(script.Parent.DebugTracing)

local SchedulingProfiler = require(script.Parent.SchedulingProfiler)

local tracing = require(Package.Scheduler).tracing

local __interactionsRef = tracing.__interactionsRef
local __subscriberRef = tracing.__subscriberRef

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactFiber = require(script.Parent["ReactFiber.new"])

local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)

local ReactWorkTags = require(script.Parent.ReactWorkTags)

local LegacyRoot = require(script.Parent.ReactRootTags).LegacyRoot
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)

local SyncLane = ReactFiberLane.SyncLane
local SyncBatchedLane = ReactFiberLane.SyncBatchedLane
local NoTimestamp = ReactFiberLane.NoTimestamp
local findUpdateLane = ReactFiberLane.findUpdateLane
local findTransitionLane = ReactFiberLane.findTransitionLane
local findRetryLane = ReactFiberLane.findRetryLane
local includesSomeLane = ReactFiberLane.includesSomeLane
local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local mergeLanes = ReactFiberLane.mergeLanes
local removeLanes = ReactFiberLane.removeLanes
local pickArbitraryLane = ReactFiberLane.pickArbitraryLane
local hasDiscreteLanes = ReactFiberLane.hasDiscreteLanes
local includesNonIdleWork = ReactFiberLane.includesNonIdleWork
local includesOnlyRetries = ReactFiberLane.includesOnlyRetries
local includesOnlyTransitions = ReactFiberLane.includesOnlyTransitions
local getNextLanes = ReactFiberLane.getNextLanes
local returnNextLanesPriority = ReactFiberLane.returnNextLanesPriority
local setCurrentUpdateLanePriority = ReactFiberLane.setCurrentUpdateLanePriority
local getCurrentUpdateLanePriority = ReactFiberLane.getCurrentUpdateLanePriority
local markStarvedLanesAsExpired = ReactFiberLane.markStarvedLanesAsExpired

local getLanesToRetrySynchronouslyOnError = ReactFiberLane.getLanesToRetrySynchronouslyOnError
local markRootUpdated = ReactFiberLane.markRootUpdated
local markRootPinged = ReactFiberLane.markRootPinged
local markRootExpired = ReactFiberLane.markRootExpired
local markDiscreteUpdatesExpired = ReactFiberLane.markDiscreteUpdatesExpired
local markRootFinished = ReactFiberLane.markRootFinished
local schedulerPriorityToLanePriority = ReactFiberLane.schedulerPriorityToLanePriority
local lanePriorityToSchedulerPriority = ReactFiberLane.lanePriorityToSchedulerPriority
local ReactFiberTransition = require(script.Parent.ReactFiberTransition)

local ReactFiberUnwindWorknew = require(script.Parent["ReactFiberUnwindWork.new"])
local unwindWork = ReactFiberUnwindWorknew.unwindWork
local unwindInterruptedWork = ReactFiberUnwindWorknew.unwindInterruptedWork
local ReactFiberThrownew = require(script.Parent["ReactFiberThrow.new"])
local throwException = ReactFiberThrownew.throwException
local createRootErrorUpdate = ReactFiberThrownew.createRootErrorUpdate
local createClassErrorUpdate = ReactFiberThrownew.createClassErrorUpdate
local ReactFiberCommitWork = require(script.Parent["ReactFiberCommitWork.new"])

local commitBeforeMutationEffectOnFiber = ReactFiberCommitWork.commitBeforeMutationLifeCycles
local commitPlacement = ReactFiberCommitWork.commitPlacement
local commitWork = ReactFiberCommitWork.commitWork
local commitDeletion = ReactFiberCommitWork.commitDeletion
local commitPassiveUnmountOnFiber = ReactFiberCommitWork.commitPassiveUnmount

local commitPassiveUnmountInsideDeletedTreeOnFiber = ReactFiberCommitWork.commitPassiveUnmountInsideDeletedTree
local commitPassiveMountOnFiber = ReactFiberCommitWork.commitPassiveMount
local commitDetachRef = ReactFiberCommitWork.commitDetachRef

local invokeLayoutEffectMountInDEV = ReactFiberCommitWork.invokeLayoutEffectMountInDEV
local invokePassiveEffectMountInDEV = ReactFiberCommitWork.invokePassiveEffectMountInDEV
local invokeLayoutEffectUnmountInDEV = ReactFiberCommitWork.invokeLayoutEffectUnmountInDEV

local invokePassiveEffectUnmountInDEV = ReactFiberCommitWork.invokePassiveEffectUnmountInDEV
local recursivelyCommitLayoutEffects = ReactFiberCommitWork.recursivelyCommitLayoutEffects

local Promise = require(Package.Promise)

local enqueueUpdate = require(script.Parent["ReactUpdateQueue.new"]).enqueueUpdate

local resetContextDependencies = require(script.Parent["ReactFiberNewContext.new"]).resetContextDependencies

local RobloxReactProfiling = require(script.Parent.RobloxReactProfiling)

local ensureRootIsScheduled

local lazyInitRefs = {
	resetHooksAfterThrowRef = nil,
	ContextOnlyDispatcherRef = nil,
	getIsUpdatingOpaqueValueInRenderPhaseInDEVRef = nil,
	originalBeginWorkRef = nil,
	completeWorkRef = nil,
}

local function originalBeginWork(current, workInProgress, renderLanes)
	if not lazyInitRefs.originalBeginWorkRef then
		lazyInitRefs.originalBeginWorkRef = require(script.Parent["ReactFiberBeginWork.new"]).beginWork
	end
	return lazyInitRefs.originalBeginWorkRef(current, workInProgress, renderLanes)
end

local function completeWork(current, workInProgress, renderLanes) -- 2 equivalent calls inferred from this helper
	if not lazyInitRefs.completeWorkRef then
		lazyInitRefs.completeWorkRef = require(script.Parent["ReactFiberCompleteWork.new"]).completeWork
	end
	return lazyInitRefs.completeWorkRef(current, workInProgress, renderLanes)
end

local ReactFiberHooks

local function initReactFiberHooks() -- 3 equivalent calls inferred from this helper
	ReactFiberHooks = require(script.Parent["ReactFiberHooks.new"])
	lazyInitRefs.resetHooksAfterThrowRef = ReactFiberHooks.resetHooksAfterThrow
	lazyInitRefs.ContextOnlyDispatcherRef = ReactFiberHooks.ContextOnlyDispatcher
	lazyInitRefs.getIsUpdatingOpaqueValueInRenderPhaseInDEVRef = ReactFiberHooks.getIsUpdatingOpaqueValueInRenderPhaseInDEV
end

local function resetHooksAfterThrow() -- 2 equivalent calls inferred from this helper
	if not lazyInitRefs.resetHooksAfterThrowRef then
		initReactFiberHooks() -- inferred equivalent call
	end
	return lazyInitRefs.resetHooksAfterThrowRef()
end

local function ContextOnlyDispatcher() -- 2 equivalent calls inferred from this helper
	if not lazyInitRefs.ContextOnlyDispatcherRef then
		initReactFiberHooks() -- inferred equivalent call
	end
	return lazyInitRefs.ContextOnlyDispatcherRef
end

local function getIsUpdatingOpaqueValueInRenderPhaseInDEV() -- 1 equivalent call inferred from this helper
	if not lazyInitRefs.getIsUpdatingOpaqueValueInRenderPhaseInDEVRef then
		initReactFiberHooks() -- inferred equivalent call
	end
	return lazyInitRefs.getIsUpdatingOpaqueValueInRenderPhaseInDEVRef()
end

local createCapturedValue = require(script.Parent.ReactCapturedValue).createCapturedValue
local pushToStack = ReactFiberStacknew.push
local popFromStack = ReactFiberStacknew.pop
local createCursor = ReactFiberStacknew.createCursor

local ReactProfilerTimer = require(script.Parent["ReactProfilerTimer.new"])

local getComponentName = require(Package.Shared).getComponentName
local ReactStrictModeWarnings = require(script.Parent["ReactStrictModeWarnings.new"])
local ReactCurrentFiber = require(script.Parent.ReactCurrentFiber)

local ReactCurrentFiberCurrent = ReactCurrentFiber.current
local resetCurrentDebugFiberInDEV = ReactCurrentFiber.resetCurrentFiber
local setCurrentDebugFiberInDEV = ReactCurrentFiber.setCurrentFiber
local ReactErrorUtils = require(Package.Shared).ReactErrorUtils
local invokeGuardedCallback = ReactErrorUtils.invokeGuardedCallback
local hasCaughtError = ReactErrorUtils.hasCaughtError
local clearCaughtError = ReactErrorUtils.clearCaughtError

local onCommitRootDevTools = require(script.Parent["ReactFiberDevToolsHook.new"]).onCommitRoot
local onCommitRootTestSelector = require(script.Parent.ReactTestSelectors).onCommitRoot

local enqueueTask = require(Package.Shared).enqueueTask
local doesFiberContain = require(script.Parent.ReactFiberTreeReflection).doesFiberContain

local ReactCurrentDispatcher = ReactSharedInternals.ReactCurrentDispatcher
local ReactCurrentOwner = ReactSharedInternals.ReactCurrentOwner
local IsSomeRendererActing = ReactSharedInternals.IsSomeRendererActing
local captureCommitPhaseErrorOnRoot

local mod = {}

mod.MutationWorkFlags = bit32.bor(
	ReactFiberFlags.Placement,
	ReactFiberFlags.Update,
	ReactFiberFlags.Ref,
	ReactFiberFlags.HostUpdate
)

exports.NoContext = 0
exports.RetryAfterError = 64

local _ = {
	Incomplete = 0,
	FatalErrored = 1,
	Errored = 2,
	Suspended = 3,
	SuspendedWithDelay = 4,
	Completed = 5,
}

local executionContext = 0

local workInProgressRoot

local workInProgress

local workInProgressRootRenderLanes = ReactFiberLane.NoLanes

exports.subtreeRenderLanes = ReactFiberLane.NoLanes
local subtreeRenderLanesCursor = createCursor(ReactFiberLane.NoLanes)

local workInProgressRootExitStatus = 0

local workInProgressRootFatalError

local workInProgressRootIncludedLanes = ReactFiberLane.NoLanes

local ReactFiberWorkInProgress = require(script.Parent.ReactFiberWorkInProgress)

local workInProgressRootSkippedLanes = ReactFiberWorkInProgress.workInProgressRootSkippedLanes

local workInProgressRootUpdatedLanes = ReactFiberLane.NoLanes

local workInProgressRootPingedLanes = ReactFiberLane.NoLanes

local mostRecentlyUpdatedRoot

local globalMostRecentFallbackTime = 0

local renderTargetTime = math.huge

local nearestProfilerOnStack

local function resetRenderTimer() -- 10 equivalent calls inferred from this helper
	renderTargetTime = now() + 500
end

function exports.getRenderTargetTime()
	return renderTargetTime
end

local hasUncaughtError = false
local firstUncaughtError
local legacyErrorBoundariesThatAlreadyFailed

local rootDoesHavePassiveEffects = false
local rootWithPendingPassiveEffects
local pendingPassiveEffectsRenderPriority = NoSchedulerPriority
local pendingPassiveEffectsLanes = ReactFiberLane.NoLanes

local rootsWithPendingDiscreteUpdates

local nestedUpdateCount = 0
local rootWithNestedUpdates

local nestedPassiveUpdateCount = 0

local spawnedWorkDuringRender

local currentEventTime = NoTimestamp
local currentEventWipLanes = ReactFiberLane.NoLanes
local currentEventPendingLanes = ReactFiberLane.NoLanes

local focusedInstanceHandle
local shouldFireAfterActiveInstanceBlur = false

function exports.getWorkInProgressRoot()
	return workInProgressRoot
end

function exports.requestEventTime()
	if bit32.band(executionContext, 48) ~= 0 then
		return now()
	end

	if currentEventTime ~= NoTimestamp then
		return currentEventTime
	end

	currentEventTime = now()
	return currentEventTime
end

function exports.requestUpdateLane(fiber)
	local mode = fiber.mode
	if bit32.band(mode, ReactTypeOfMode.BlockingMode) == ReactTypeOfMode.NoMode then
		return SyncLane
	elseif bit32.band(mode, ReactTypeOfMode.ConcurrentMode) == ReactTypeOfMode.NoMode then
		if getCurrentPriorityLevel() == ImmediateSchedulerPriority then
			return SyncLane
		end
		return SyncBatchedLane
	end
	if
		not ReactFeatureFlags.deferRenderPhaseUpdateToNextBatch
		and bit32.band(executionContext, 16) ~= 0
		and workInProgressRootRenderLanes ~= ReactFiberLane.NoLanes
	then
		return pickArbitraryLane(workInProgressRootRenderLanes)
	end

	if currentEventWipLanes == ReactFiberLane.NoLanes then
		currentEventWipLanes = workInProgressRootIncludedLanes
	end

	if ReactFiberTransition.requestCurrentTransition() ~= ReactFiberTransition.NoTransition then
		if currentEventPendingLanes ~= ReactFiberLane.NoLanes then
			if mostRecentlyUpdatedRoot ~= nil then
				currentEventPendingLanes = mostRecentlyUpdatedRoot.pendingLanes
			else
				currentEventPendingLanes = ReactFiberLane.NoLanes
			end
		end
		return findTransitionLane(currentEventWipLanes, currentEventPendingLanes)
	end

	local schedulerPriority = getCurrentPriorityLevel()

	local lane

	if bit32.band(executionContext, 4) ~= 0 and schedulerPriority == UserBlockingSchedulerPriority then
		lane = findUpdateLane(ReactFiberLane.InputDiscreteLanePriority, currentEventWipLanes)
	else
		local schedulerLanePriority = schedulerPriorityToLanePriority(schedulerPriority)

		if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
			local currentUpdateLanePriority = getCurrentUpdateLanePriority()

			if
				schedulerLanePriority ~= currentUpdateLanePriority
				and currentUpdateLanePriority ~= ReactFiberLane.NoLanePriority
				and __DEV__
			then
				console.error(
					"Expected current scheduler lane priority %s to match current update lane priority %s",
					tostring(schedulerLanePriority),
					tostring(currentUpdateLanePriority)
				)
			end
		end

		lane = findUpdateLane(schedulerLanePriority, currentEventWipLanes)
	end

	return lane
end

function requestRetryLane(fiber)
	local mode = fiber.mode
	if bit32.band(mode, ReactTypeOfMode.BlockingMode) == ReactTypeOfMode.NoMode then
		return SyncLane
	elseif bit32.band(mode, ReactTypeOfMode.ConcurrentMode) == ReactTypeOfMode.NoMode then
		if getCurrentPriorityLevel() == ImmediateSchedulerPriority then
			return SyncLane
		end
		return SyncBatchedLane
	end

	if currentEventWipLanes == ReactFiberLane.NoLanes then
		currentEventWipLanes = workInProgressRootIncludedLanes
	end
	return findRetryLane(currentEventWipLanes)
end

function exports.scheduleUpdateOnFiber(fiber, lane, eventTime: number)
	mod.checkForNestedUpdates()

	local root = mod.markUpdateLaneFromFiberToRoot(fiber, lane)
	if root == nil then
		return nil
	end

	markRootUpdated(root, lane, eventTime)

	if root == workInProgressRoot then
		mod.warnAboutRenderPhaseUpdatesInDEV(fiber)

		if ReactFeatureFlags.deferRenderPhaseUpdateToNextBatch or bit32.band(executionContext, 16) == 0 then
			workInProgressRootUpdatedLanes = mergeLanes(workInProgressRootUpdatedLanes, lane)
		end
		if workInProgressRootExitStatus == 4 then
			mod.markRootSuspended(root, workInProgressRootRenderLanes)
		end
	end

	local priorityLevel = getCurrentPriorityLevel()

	if lane == SyncLane then
		if bit32.band(executionContext, 8) ~= 0 and bit32.band(executionContext, 48) == 0 then
			mod.schedulePendingInteractions(root, lane)

			mod.performSyncWorkOnRoot(root)
		else
			ensureRootIsScheduled(root, eventTime)
			mod.schedulePendingInteractions(root, lane)
			if executionContext == 0 then
				resetRenderTimer() -- inferred equivalent call

				flushSyncCallbackQueue()
			end
		end
	else
		if
			bit32.band(executionContext, 4) ~= 0
			and (priorityLevel == UserBlockingSchedulerPriority or priorityLevel == ImmediateSchedulerPriority)
		then
			if rootsWithPendingDiscreteUpdates == nil then
				rootsWithPendingDiscreteUpdates = Set.new({ root })
			else
				rootsWithPendingDiscreteUpdates:add(root)
			end
		end

		ensureRootIsScheduled(root, eventTime)
		mod.schedulePendingInteractions(root, lane)
	end

	mostRecentlyUpdatedRoot = root
	return root
end

function mod.markUpdateLaneFromFiberToRoot(sourceFiber, lane)
	sourceFiber.lanes = mergeLanes(sourceFiber.lanes, lane)
	local alternate = sourceFiber.alternate
	if alternate ~= nil then
		alternate.lanes = mergeLanes(alternate.lanes, lane)
	end
	if __DEV__ and alternate == nil and bit32.band(
		sourceFiber.flags,
		bit32.bor(ReactFiberFlags.Placement, ReactFiberFlags.Hydrating)
	) ~= ReactFiberFlags.NoFlags then
		mod.warnAboutUpdateOnNotYetMountedFiberInDEV(sourceFiber)
	end

	local node = sourceFiber
	local parent = sourceFiber.return_
	while parent ~= nil do
		parent.childLanes = mergeLanes(parent.childLanes, lane)
		local alternate = parent.alternate
		if alternate ~= nil then
			alternate.childLanes = mergeLanes(alternate.childLanes, lane)
		elseif __DEV__ and bit32.band(
			parent.flags,
			bit32.bor(ReactFiberFlags.Placement, ReactFiberFlags.Hydrating)
		) ~= ReactFiberFlags.NoFlags then
			mod.warnAboutUpdateOnNotYetMountedFiberInDEV(sourceFiber)
		end

		node = parent
		parent = parent.return_
	end
	if node.tag == ReactWorkTags.HostRoot then
		return node.stateNode
	end

	return nil
end

ensureRootIsScheduled = function(root, currentTime: number)
	local existingCallbackNode = root.callbackNode

	markStarvedLanesAsExpired(root, currentTime)

	local lanes
	if root == workInProgressRoot then
		lanes = workInProgressRootRenderLanes
	else
		lanes = ReactFiberLane.NoLanes
	end

	local nextLanes = getNextLanes(root, lanes)

	local newCallbackPriority = returnNextLanesPriority()

	if nextLanes == ReactFiberLane.NoLanes then
		if existingCallbackNode ~= nil then
			cancelCallback(existingCallbackNode)
			root.callbackNode = nil
			root.callbackPriority = ReactFiberLane.NoLanePriority
		end
		return
	end

	if existingCallbackNode ~= nil then
		local existingCallbackPriority = root.callbackPriority
		if existingCallbackPriority == newCallbackPriority then
			return
		end

		cancelCallback(existingCallbackNode)
	end

	local newCallbackNode = if newCallbackPriority == ReactFiberLane.SyncLanePriority
		then scheduleSyncCallback(function()
			local profileRunning = RobloxReactProfiling.profileRootBeforeUnitOfWork(root)
			local ret = mod.performSyncWorkOnRoot(root)
			RobloxReactProfiling.profileRootAfterYielding(profileRunning)
			return ret
		end)
		elseif newCallbackPriority == ReactFiberLane.SyncBatchedLanePriority
		then scheduleCallback(ImmediateSchedulerPriority, function()
			local profileRunning = RobloxReactProfiling.profileRootBeforeUnitOfWork(root)
			local ret = mod.performSyncWorkOnRoot(root)
			RobloxReactProfiling.profileRootAfterYielding(profileRunning)
			return ret
		end)
		else scheduleCallback(lanePriorityToSchedulerPriority(newCallbackPriority), function()
			local profileRunning = RobloxReactProfiling.profileRootBeforeUnitOfWork(root)
			local ret = mod.performConcurrentWorkOnRoot(root)
			RobloxReactProfiling.profileRootAfterYielding(profileRunning)
			return ret
		end)

	root.callbackPriority = newCallbackPriority
	root.callbackNode = newCallbackNode
end

function mod.performConcurrentWorkOnRoot(root)
	currentEventTime = NoTimestamp
	currentEventWipLanes = ReactFiberLane.NoLanes
	currentEventPendingLanes = ReactFiberLane.NoLanes

	invariant(
		bit32.band(executionContext, 48) == 0,
		"Should not already be working."
	)

	local originalCallbackNode = root.callbackNode
	local didFlushPassiveEffects = exports.flushPassiveEffects()
	if didFlushPassiveEffects and root.callbackNode ~= originalCallbackNode then
		return nil
	end

	local lanes = getNextLanes(
		root,
		if root == workInProgressRoot then workInProgressRootRenderLanes else ReactFiberLane.NoLanes
	)
	if lanes == ReactFiberLane.NoLanes then
		return nil
	end

	local exitStatus = mod.renderRootConcurrent(root, lanes)

	if includesSomeLane(workInProgressRootIncludedLanes, workInProgressRootUpdatedLanes) then
		mod.prepareFreshStack(root, ReactFiberLane.NoLanes)
	elseif exitStatus ~= 0 then
		if exitStatus == 2 then
			executionContext = bit32.bor(executionContext, 64)

			if root.hydrate then
				root.hydrate = false
				ReactFiberHostConfig.clearContainer(root.containerInfo)
			end

			lanes = getLanesToRetrySynchronouslyOnError(root)
			if lanes ~= ReactFiberLane.NoLanes then
				exitStatus = mod.renderRootSync(root, lanes)
			end
		end

		if exitStatus == 1 then
			local fatalError = workInProgressRootFatalError
			mod.prepareFreshStack(root, ReactFiberLane.NoLanes)
			mod.markRootSuspended(root, lanes)
			ensureRootIsScheduled(root, now())
			error(fatalError)
		end

		local finishedWork = root.current.alternate
		root.finishedWork = finishedWork
		root.finishedLanes = lanes
		mod.finishConcurrentRender(root, exitStatus, lanes)
	end

	ensureRootIsScheduled(root, now())
	if root.callbackNode == originalCallbackNode then
		return function()
			local profileRunning = RobloxReactProfiling.profileRootBeforeUnitOfWork(root)
			local ret = mod.performConcurrentWorkOnRoot(root)
			RobloxReactProfiling.profileRootAfterYielding(profileRunning)
			return ret
		end
	end

	return nil
end

local actingUpdatesScopeDepth = 0
local didWarnAboutUsingActInProd = false

function shouldForceFlushFallbacksInDEV()
	return __DEV__ and actingUpdatesScopeDepth > 0
end

function mod.finishConcurrentRender(root, exitStatus, lanes)
	if exitStatus == 0 or exitStatus == 1 then
		invariant(false, "Root did not complete. This is a bug in React.")
	elseif exitStatus == 2 then
		mod.commitRoot(root)
	elseif exitStatus == 3 then
		mod.markRootSuspended(root, lanes)

		if includesOnlyRetries(lanes) and not shouldForceFlushFallbacksInDEV() then
			local msUntilTimeout = globalMostRecentFallbackTime + 500 - now()

			if msUntilTimeout > 10 then
				local nextLanes = getNextLanes(root, ReactFiberLane.NoLanes)
				if nextLanes ~= ReactFiberLane.NoLanes then
					return
				end
				local suspendedLanes = root.suspendedLanes
				if not isSubsetOfLanes(suspendedLanes, lanes) then
					local eventTime = exports.requestEventTime()
					markRootPinged(root, suspendedLanes, eventTime)
					return
				end

				root.timeoutHandle = ReactFiberHostConfig.scheduleTimeout(function()
					return mod.commitRoot(root)
				end, msUntilTimeout)
				return
			end
		end

		mod.commitRoot(root)
	elseif exitStatus == 4 then
		mod.markRootSuspended(root, lanes)

		if includesOnlyTransitions(lanes) then
			return
		end

		if not shouldForceFlushFallbacksInDEV() then
			local eventTimeMs = ReactFiberLane.getMostRecentEventTime(root, lanes)

			local timeElapsedMs = now() - eventTimeMs
			local msUntilTimeout = jnd(timeElapsedMs) - timeElapsedMs

			if msUntilTimeout > 10 then
				root.timeoutHandle = ReactFiberHostConfig.scheduleTimeout(function()
					return mod.commitRoot(root)
				end, msUntilTimeout)
				return
			end
		end

		mod.commitRoot(root)
	elseif exitStatus == 5 then
		mod.commitRoot(root)
	else
		invariant(false, "Unknown root exit status.")
	end
end

function mod.markRootSuspended(root, suspendedLanes)
	suspendedLanes = removeLanes(suspendedLanes, workInProgressRootPingedLanes)
	suspendedLanes = removeLanes(suspendedLanes, workInProgressRootUpdatedLanes)
	ReactFiberLane.markRootSuspended(root, suspendedLanes)
end

function mod.performSyncWorkOnRoot(root)
	invariant(
		bit32.band(executionContext, 48) == 0,
		"Should not already be working."
	)

	exports.flushPassiveEffects()
	local lanes, exitStatus

	if root == workInProgressRoot and includesSomeLane(root.expiredLanes, workInProgressRootRenderLanes) then
		lanes = workInProgressRootRenderLanes
		exitStatus = mod.renderRootSync(root, lanes)

		if includesSomeLane(
			workInProgressRootIncludedLanes,
			workInProgressRootUpdatedLanes
		) then
			lanes = getNextLanes(root, lanes)
			exitStatus = mod.renderRootSync(root, lanes)
		end
	else
		lanes = getNextLanes(root, ReactFiberLane.NoLanes)
		exitStatus = mod.renderRootSync(root, lanes)
	end

	if root.tag ~= LegacyRoot and exitStatus == 2 then
		executionContext = bit32.bor(executionContext, 64)

		if root.hydrate then
			root.hydrate = false
			ReactFiberHostConfig.clearContainer(root.containerInfo)
		end

		lanes = getLanesToRetrySynchronouslyOnError(root)
		if lanes ~= ReactFiberLane.NoLanes then
			exitStatus = mod.renderRootSync(root, lanes)
		end
	end

	if exitStatus == 1 then
		local fatalError = workInProgressRootFatalError
		mod.prepareFreshStack(root, ReactFiberLane.NoLanes)
		mod.markRootSuspended(root, lanes)
		ensureRootIsScheduled(root, now())
		error(fatalError)
	end

	local finishedWork = root.current.alternate
	root.finishedWork = finishedWork
	root.finishedLanes = lanes
	mod.commitRoot(root)

	ensureRootIsScheduled(root, now())

	return nil
end

function exports.flushRoot(root, lanes)
	markRootExpired(root, lanes)
	ensureRootIsScheduled(root, now())

	if bit32.band(executionContext, 48) == 0 then
		resetRenderTimer() -- inferred equivalent call

		flushSyncCallbackQueue()
	end
end

function exports.getExecutionContext()
	return executionContext
end

function exports.flushDiscreteUpdates()
	if bit32.band(executionContext, 49) ~= 0 then
		if __DEV__ and bit32.band(executionContext, 16) ~= 0 then
			console.error(
				"unstable_flushDiscreteUpdates: Cannot flush updates when React is already rendering."
			)
		end

		return
	end
	mod.flushPendingDiscreteUpdates()

	exports.flushPassiveEffects()
end

function exports.deferredUpdates(fn)
	if not ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
		return runWithPriority(NormalSchedulerPriority, fn)
	end

	local previousLanePriority = getCurrentUpdateLanePriority()
	local ok, result

	if __YOLO__ then
		ok = true
		setCurrentUpdateLanePriority(ReactFiberLane.DefaultLanePriority)
		result = runWithPriority(NormalSchedulerPriority, fn)
	else
		setCurrentUpdateLanePriority(ReactFiberLane.DefaultLanePriority)

		ok, result = xpcall(runWithPriority, describeError, NormalSchedulerPriority, fn)
	end

	setCurrentUpdateLanePriority(previousLanePriority)

	if ok then
		return result
	end
	error(result)
end

function mod.flushPendingDiscreteUpdates()
	if rootsWithPendingDiscreteUpdates ~= nil then
		local roots = rootsWithPendingDiscreteUpdates
		rootsWithPendingDiscreteUpdates = nil
		roots:forEach(function(root)
			markDiscreteUpdatesExpired(root)
			ensureRootIsScheduled(root, now())
		end)
	end

	flushSyncCallbackQueue()
end

function exports.batchedUpdates(fn, a)
	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 1)
	local ok, result

	if __YOLO__ then
		ok = true
		result = fn(a)
	else
		ok, result = xpcall(fn, describeError, a)
	end

	executionContext = prevExecutionContext
	if executionContext == 0 then
		resetRenderTimer() -- inferred equivalent call

		flushSyncCallbackQueue()
	end

	if ok then
		return result
	end
	error(result)
end

function exports.batchedEventUpdates(fn, a)
	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 2)
	local ok, result

	if __YOLO__ then
		ok = true
		result = fn(a)
	else
		ok, result = xpcall(fn, describeError, a)
	end

	executionContext = prevExecutionContext
	if executionContext == 0 then
		resetRenderTimer() -- inferred equivalent call

		flushSyncCallbackQueue()
	end

	if ok then
		return result
	end
	error(result)
end

function exports.discreteUpdates(fn, a, b, c, d)
	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 4)

	if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
		local previousLanePriority = getCurrentUpdateLanePriority()

		setCurrentUpdateLanePriority(ReactFiberLane.InputDiscreteLanePriority)
		local ok, result = xpcall(runWithPriority, describeError, UserBlockingSchedulerPriority, function()
			return fn(a, b, c, d)
		end)

		setCurrentUpdateLanePriority(previousLanePriority)
		executionContext = prevExecutionContext
		if executionContext == 0 then
			resetRenderTimer() -- inferred equivalent call

			flushSyncCallbackQueue()
		end

		if ok then
			return result
		end
		error(result)
	else
		local ok, result = xpcall(runWithPriority, describeError, UserBlockingSchedulerPriority, function()
			return fn(a, b, c, d)
		end)

		executionContext = prevExecutionContext
		if executionContext == 0 then
			resetRenderTimer() -- inferred equivalent call

			flushSyncCallbackQueue()
		end

		if ok then
			return result
		end
		error(result)
	end
end

function exports.unbatchedUpdates(fn, a)
	local prevExecutionContext = executionContext
	executionContext = bit32.band(executionContext, 0xFFFFFFFE)
	executionContext = bit32.bor(executionContext, 8)
	local ok, result

	if __YOLO__ then
		ok = true
		result = fn(a)
	else
		ok, result = xpcall(fn, describeError, a)
	end

	executionContext = prevExecutionContext
	if executionContext == 0 then
		resetRenderTimer() -- inferred equivalent call

		flushSyncCallbackQueue()
	end

	if ok then
		return result
	end
	error(result)
end

function exports.flushSync(fn, a)
	local prevExecutionContext = executionContext

	if bit32.band(prevExecutionContext, 48) ~= 0 then
		if __DEV__ then
			console.error(
				"flushSync was called from inside a lifecycle method. React cannot flush when React is already rendering. Consider moving this call to a scheduler task or micro task."
			)
		end

		return fn(a)
	end
	executionContext = bit32.bor(executionContext, 1)

	if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
		local previousLanePriority = getCurrentUpdateLanePriority()

		setCurrentUpdateLanePriority(ReactFiberLane.SyncLanePriority)
		local ok, result

		if __YOLO__ then
			ok = true
			setCurrentUpdateLanePriority(ReactFiberLane.SyncLanePriority)
			if fn then
				result = runWithPriority(ImmediateSchedulerPriority, function()
					return fn(a)
				end)
			else
				result = nil
			end
		elseif fn then
			ok, result = xpcall(runWithPriority, describeError, ImmediateSchedulerPriority, function()
				return fn(a)
			end)
		else
			ok = true

			result = nil
		end

		setCurrentUpdateLanePriority(previousLanePriority)
		executionContext = prevExecutionContext

		flushSyncCallbackQueue()

		if not ok then
			error(result)
		end
		return result
	end

	local ok, result

	if __YOLO__ then
		ok = true
		if fn then
			result = runWithPriority(ImmediateSchedulerPriority, function()
				return fn(a)
			end)
		else
			result = nil
		end
	elseif fn then
		ok, result = xpcall(runWithPriority, describeError, ImmediateSchedulerPriority, function()
			return fn(a)
		end)
	else
		ok = true

		result = nil
	end

	executionContext = prevExecutionContext

	flushSyncCallbackQueue()
	if not ok then
		error(result)
	end
	return result
end

function exports.flushControlled(fn)
	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 1)
	if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
		local previousLanePriority = getCurrentUpdateLanePriority()

		setCurrentUpdateLanePriority(ReactFiberLane.SyncLanePriority)

		local ok, result = xpcall(runWithPriority, describeError, ImmediateSchedulerPriority, fn)

		setCurrentUpdateLanePriority(previousLanePriority)

		executionContext = prevExecutionContext
		if executionContext == 0 then
			resetRenderTimer() -- inferred equivalent call

			flushSyncCallbackQueue()
		end

		if not ok then
			error(result)
		end
	else
		local ok, result = xpcall(runWithPriority, describeError, ImmediateSchedulerPriority, fn)

		executionContext = prevExecutionContext
		if executionContext == 0 then
			resetRenderTimer() -- inferred equivalent call

			flushSyncCallbackQueue()
		end

		if not ok then
			error(result)
		end
	end
end

function exports.pushRenderLanes(fiber, lanes)
	pushToStack(subtreeRenderLanesCursor, exports.subtreeRenderLanes, fiber)
	exports.subtreeRenderLanes = mergeLanes(exports.subtreeRenderLanes, lanes)
	workInProgressRootIncludedLanes = mergeLanes(workInProgressRootIncludedLanes, lanes)
end

function exports.popRenderLanes(fiber)
	exports.subtreeRenderLanes = subtreeRenderLanesCursor.current
	popFromStack(subtreeRenderLanesCursor, fiber)
end

function mod.prepareFreshStack(root, lanes)
	root.finishedWork = nil
	root.finishedLanes = ReactFiberLane.NoLanes

	local timeoutHandle = root.timeoutHandle
	if timeoutHandle ~= ReactFiberHostConfig.noTimeout then
		root.timeoutHandle = ReactFiberHostConfig.noTimeout

		ReactFiberHostConfig.cancelTimeout(timeoutHandle)
	end

	if workInProgress ~= nil then
		local interruptedWork = workInProgress.return_
		while interruptedWork ~= nil do
			unwindInterruptedWork(interruptedWork)
			interruptedWork = interruptedWork.return_
		end
	end
	workInProgressRoot = root
	workInProgress = ReactFiber.createWorkInProgress(root.current, nil)
	workInProgressRootRenderLanes = lanes
	exports.subtreeRenderLanes = lanes
	workInProgressRootIncludedLanes = lanes
	workInProgressRootExitStatus = 0
	workInProgressRootFatalError = nil
	workInProgressRootSkippedLanes(ReactFiberLane.NoLanes)
	workInProgressRootUpdatedLanes = ReactFiberLane.NoLanes
	workInProgressRootPingedLanes = ReactFiberLane.NoLanes

	if ReactFeatureFlags.enableSchedulerTracing then
		spawnedWorkDuringRender = nil
	end

	if __DEV__ then
		ReactStrictModeWarnings.discardPendingWarnings()
	end
end

function mod.handleError(root, thrownValue)
	while true do
		local erroredWork = workInProgress

		local ok, yetAnotherThrownValue = pcall(function()
			resetContextDependencies()
			resetHooksAfterThrow() -- inferred equivalent call
			resetCurrentDebugFiberInDEV()

			ReactCurrentOwner.current = nil

			if erroredWork == nil or erroredWork.return_ == nil then
				workInProgressRootExitStatus = 1
				workInProgressRootFatalError = thrownValue

				workInProgress = nil

				return
			end

			if ReactFeatureFlags.enableProfilerTimer and bit32.band(
				erroredWork.mode,
				ReactTypeOfMode.ProfileMode
			) ~= 0 then
				ReactProfilerTimer.stopProfilerTimerIfRunningAndRecordDelta(
					erroredWork,
					true
				)
			end

			throwException(
				root,
				erroredWork.return_,
				erroredWork,
				thrownValue,
				workInProgressRootRenderLanes,
				exports.onUncaughtError,
				exports.renderDidError
			)
			mod.completeUnitOfWork(erroredWork)
		end)
		if ok then
			return
		end

		thrownValue = yetAnotherThrownValue
		if workInProgress == erroredWork and erroredWork ~= nil then
			erroredWork = erroredWork.return_
			workInProgress = erroredWork
		else
			erroredWork = workInProgress
		end
	end
end

function mod.pushDispatcher()
	local prevDispatcher = ReactCurrentDispatcher.current

	ReactCurrentDispatcher.current = ContextOnlyDispatcher() -- inferred equivalent call
	if prevDispatcher == nil then
		return ContextOnlyDispatcher() -- inferred equivalent call
	end

	return prevDispatcher
end

function mod.popDispatcher(current)
	ReactCurrentDispatcher.current = current
end

function mod.pushInteractions(root)
	if ReactFeatureFlags.enableSchedulerTracing then
		local prevInteractions = __interactionsRef.current
		__interactionsRef.current = root.memoizedInteractions
		return prevInteractions
	end
	return nil
end

function mod.popInteractions(prevInteractions)
	if ReactFeatureFlags.enableSchedulerTracing then
		__interactionsRef.current = prevInteractions
	end
end

function exports.markCommitTimeOfFallback()
	globalMostRecentFallbackTime = now()
end

function exports.markSkippedUpdateLanes(p)
	ReactFiberWorkInProgress.markSkippedUpdateLanes(p)
end

function exports.renderDidSuspend()
	if workInProgressRootExitStatus == 0 then
		workInProgressRootExitStatus = 3
	end
end

function exports.renderDidSuspendDelayIfPossible()
	if workInProgressRootExitStatus == 0 or workInProgressRootExitStatus == 3 then
		workInProgressRootExitStatus = 4
	end

	if
		workInProgressRoot ~= nil
		and (
			includesNonIdleWork(workInProgressRootSkippedLanes())
			or includesNonIdleWork(workInProgressRootUpdatedLanes)
		)
	then
		mod.markRootSuspended(workInProgressRoot, workInProgressRootRenderLanes)
	end
end

function exports.renderDidError()
	if workInProgressRootExitStatus ~= 5 then
		workInProgressRootExitStatus = 2
	end
end

function exports.renderHasNotSuspendedYet(): boolean
	return workInProgressRootExitStatus == 0
end

function mod.renderRootSync(root, lanes)
	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 16)
	local prevDispatcher = mod.pushDispatcher()

	if workInProgressRoot ~= root or workInProgressRootRenderLanes ~= lanes then
		mod.prepareFreshStack(root, lanes)
		mod.startWorkOnPendingInteractions(root, lanes)
	end

	local prevInteractions = mod.pushInteractions(root)

	if __DEV__ and enableDebugTracing then
		DebugTracing.logRenderStarted(lanes)
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markRenderStarted(lanes)
	end

	while true do
		local ok
		local thrownValue
		if __YOLO__ then
			ok = true
			mod.workLoopSync()
		else
			ok, thrownValue = xpcall(mod.workLoopSync, describeError)
		end

		if ok then
			break
		end
		mod.handleError(root, thrownValue)
	end

	resetContextDependencies()
	if ReactFeatureFlags.enableSchedulerTracing then
		mod.popInteractions(prevInteractions)
	end

	executionContext = prevExecutionContext
	mod.popDispatcher(prevDispatcher)

	if workInProgress ~= nil then
		invariant(
			false,
			"Cannot commit an incomplete root. This error is likely caused by a bug in React. Please file an issue."
		)
	end

	if __DEV__ and enableDebugTracing then
		DebugTracing.logRenderStopped()
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markRenderStopped()
	end

	workInProgressRoot = nil
	workInProgressRootRenderLanes = ReactFiberLane.NoLanes

	return workInProgressRootExitStatus
end

function mod.workLoopSync()
	while workInProgress ~= nil do
		mod.performUnitOfWork(workInProgress)
	end
end

function mod.renderRootConcurrent(root, lanes)
	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 16)
	local prevDispatcher = mod.pushDispatcher()

	if workInProgressRoot ~= root or workInProgressRootRenderLanes ~= lanes then
		resetRenderTimer() -- inferred equivalent call
		mod.prepareFreshStack(root, lanes)
		mod.startWorkOnPendingInteractions(root, lanes)
	end

	local prevInteractions = mod.pushInteractions(root)

	if __DEV__ and enableDebugTracing then
		DebugTracing.logRenderStarted(lanes)
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markRenderStarted(lanes)
	end

	while true do
		local ok, thrownValue

		if __YOLO__ then
			ok = true
			thrownValue = "break"
			mod.workLoopConcurrent()
		else
			ok, thrownValue = xpcall(mod.workLoopConcurrent, describeError)
			if ok then
				thrownValue = "break"
			end
		end

		if thrownValue == "break" then
			break
		end
		if not ok then
			mod.handleError(root, thrownValue)
		end
	end
	resetContextDependencies()
	if ReactFeatureFlags.enableSchedulerTracing then
		mod.popInteractions(prevInteractions)
	end

	mod.popDispatcher(prevDispatcher)
	executionContext = prevExecutionContext

	if __DEV__ and enableDebugTracing then
		DebugTracing.logRenderStopped()
	end

	if workInProgress ~= nil then
		if enableSchedulingProfiler then
			SchedulingProfiler.markRenderYielded()
		end
		return 0
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markRenderStopped()
	end

	workInProgressRoot = nil
	workInProgressRootRenderLanes = ReactFiberLane.NoLanes

	return workInProgressRootExitStatus
end

function mod.workLoopConcurrent()
	while workInProgress ~= nil and not shouldYield() do
		mod.performUnitOfWork(workInProgress)
	end
end

if ReactFeatureFlags.enableWorkLoopTrims then
	function mod.performUnitOfWork(unitOfWork)
		local profileUnitOfWork = RobloxReactProfiling.enableUnitOfWorkProfiling
		local profileRunning
		if profileUnitOfWork then
			profileRunning = RobloxReactProfiling.profileUnitOfWorkBefore(unitOfWork)
		end

		local current = unitOfWork.alternate
		if __DEV__ then
			setCurrentDebugFiberInDEV(unitOfWork)
		end

		local next_

		if
			ReactFeatureFlags.enableProfilerTimer
			and bit32.band(unitOfWork.mode, ReactTypeOfMode.ProfileMode) ~= ReactTypeOfMode.NoMode
		then
			ReactProfilerTimer.startProfilerTimer(unitOfWork)
			next_ = mod.beginWork(current, unitOfWork, exports.subtreeRenderLanes)
			ReactProfilerTimer.stopProfilerTimerIfRunningAndRecordDelta(unitOfWork, true)
		else
			next_ = mod.beginWork(current, unitOfWork, exports.subtreeRenderLanes)
		end

		if __DEV__ then
			resetCurrentDebugFiberInDEV()
		end
		unitOfWork.memoizedProps = unitOfWork.pendingProps
		if next_ == nil then
			mod.completeUnitOfWork(unitOfWork)
		else
			workInProgress = next_
		end

		ReactCurrentOwner.current = nil

		if profileUnitOfWork then
			RobloxReactProfiling.profileUnitOfWorkAfter(profileRunning)
		end
	end
else
	function mod.performUnitOfWork(unitOfWork)
		local profileRunning = RobloxReactProfiling.profileUnitOfWorkBefore(unitOfWork)

		local current = unitOfWork.alternate
		setCurrentDebugFiberInDEV(unitOfWork)

		local next_

		if
			ReactFeatureFlags.enableProfilerTimer
			and bit32.band(unitOfWork.mode, ReactTypeOfMode.ProfileMode) ~= ReactTypeOfMode.NoMode
		then
			ReactProfilerTimer.startProfilerTimer(unitOfWork)
			next_ = mod.beginWork(current, unitOfWork, exports.subtreeRenderLanes)
			ReactProfilerTimer.stopProfilerTimerIfRunningAndRecordDelta(unitOfWork, true)
		else
			next_ = mod.beginWork(current, unitOfWork, exports.subtreeRenderLanes)
		end

		resetCurrentDebugFiberInDEV()
		unitOfWork.memoizedProps = unitOfWork.pendingProps
		if next_ == nil then
			mod.completeUnitOfWork(unitOfWork)
		else
			workInProgress = next_
		end

		ReactCurrentOwner.current = nil

		RobloxReactProfiling.profileUnitOfWorkAfter(profileRunning)
	end
end

function mod.completeUnitOfWork(unitOfWork)
	local completedWork = unitOfWork

	repeat
		local current = completedWork.alternate
		local returnFiber = completedWork.return_

		if bit32.band(completedWork.flags, ReactFiberFlags.Incomplete) == ReactFiberFlags.NoFlags then
			if ReactFeatureFlags.enableWorkLoopTrims then
				if __DEV__ then
					setCurrentDebugFiberInDEV(completedWork)
				end
			else
				setCurrentDebugFiberInDEV(completedWork)
			end

			local next_

			if
				not ReactFeatureFlags.enableProfilerTimer
				or bit32.band(completedWork.mode, ReactTypeOfMode.ProfileMode) == ReactTypeOfMode.NoMode
			then
				next_ = completeWork(current, completedWork, exports.subtreeRenderLanes) -- inferred equivalent call
			else
				ReactProfilerTimer.startProfilerTimer(completedWork)
				next_ = completeWork(current, completedWork, exports.subtreeRenderLanes) -- inferred equivalent call

				ReactProfilerTimer.stopProfilerTimerIfRunningAndRecordDelta(
					completedWork,
					false
				)
			end
			if ReactFeatureFlags.enableWorkLoopTrims then
				if __DEV__ then
					resetCurrentDebugFiberInDEV()
				end
			else
				resetCurrentDebugFiberInDEV()
			end

			if next_ ~= nil then
				workInProgress = next_
				return
			end
		else
			local next_ = unwindWork(completedWork, exports.subtreeRenderLanes)

			if next_ ~= nil then
				next_.flags = bit32.band(next_.flags, ReactFiberFlags.HostEffectMask)
				workInProgress = next_
				return
			end

			if
				ReactFeatureFlags.enableProfilerTimer
				and bit32.band(completedWork.mode, ReactTypeOfMode.ProfileMode) ~= ReactTypeOfMode.NoMode
			then
				ReactProfilerTimer.stopProfilerTimerIfRunningAndRecordDelta(
					completedWork,
					false
				)

				local actualDuration = completedWork.actualDuration or 0
				local child = completedWork.child
				while child ~= nil do
					actualDuration += child.actualDuration or 0
					child = child.sibling
				end
				completedWork.actualDuration = actualDuration
			end

			if returnFiber ~= nil then
				returnFiber.flags = bit32.bor(returnFiber.flags, ReactFiberFlags.Incomplete)
				returnFiber.subtreeFlags = ReactFiberFlags.NoFlags
				returnFiber.deletions = nil
			end
		end

		local siblingFiber = completedWork.sibling
		if siblingFiber ~= nil then
			workInProgress = siblingFiber
			return
		end

		completedWork = returnFiber

		workInProgress = completedWork
	until completedWork == nil

	if workInProgressRootExitStatus == 0 then
		workInProgressRootExitStatus = 5
	end
end

function mod.commitRoot(root)
	local renderPriorityLevel = getCurrentPriorityLevel()
	runWithPriority(ImmediateSchedulerPriority, function()
		RobloxReactProfiling.profileCommitBefore()
		local ret = mod.commitRootImpl(root, renderPriorityLevel)
		RobloxReactProfiling.profileCommitAfter()
		return ret
	end)
	return nil
end

function mod.commitRootImpl(root, renderPriorityLevel)
	repeat
		exports.flushPassiveEffects()
	until rootWithPendingPassiveEffects == nil
	flushRenderPhaseStrictModeWarningsInDEV()

	invariant(
		bit32.band(executionContext, 48) == 0,
		"Should not already be working."
	)

	local finishedWork = root.finishedWork
	local lanes = root.finishedLanes

	if __DEV__ and enableDebugTracing then
		DebugTracing.logCommitStarted(lanes)
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markCommitStarted(lanes)
	end

	if finishedWork == nil then
		if __DEV__ and enableDebugTracing then
			DebugTracing.logCommitStopped()
		end

		if enableSchedulingProfiler then
			SchedulingProfiler.markCommitStopped(root)
		end

		return nil
	end
	root.finishedWork = nil
	root.finishedLanes = ReactFiberLane.NoLanes

	invariant(
		finishedWork ~= root.current,
		"Cannot commit the same tree as before. This error is likely caused by a bug in React. Please file an issue."
	)

	root.callbackNode = nil

	local remainingLanes = mergeLanes(finishedWork.lanes, finishedWork.childLanes)
	markRootFinished(root, remainingLanes)

	if
		rootsWithPendingDiscreteUpdates ~= nil
		and not hasDiscreteLanes(remainingLanes)
		and rootsWithPendingDiscreteUpdates:has(root)
	then
		rootsWithPendingDiscreteUpdates:delete(root)
	end

	if root == workInProgressRoot then
		workInProgressRoot = nil
		workInProgress = nil
		workInProgressRootRenderLanes = ReactFiberLane.NoLanes
	end

	local subtreeHasEffects = bit32.band(
		finishedWork.subtreeFlags,
		bit32.bor(
			ReactFiberFlags.BeforeMutationMask,
			ReactFiberFlags.MutationMask,
			ReactFiberFlags.LayoutMask,
			ReactFiberFlags.PassiveMask
		)
	) ~= ReactFiberFlags.NoFlags
	local rootHasEffect = bit32.band(
		finishedWork.flags,
		bit32.bor(
			ReactFiberFlags.BeforeMutationMask,
			ReactFiberFlags.MutationMask,
			ReactFiberFlags.LayoutMask,
			ReactFiberFlags.PassiveMask
		)
	) ~= ReactFiberFlags.NoFlags

	if subtreeHasEffects or rootHasEffect then
		local previousLanePriority
		if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
			previousLanePriority = getCurrentUpdateLanePriority()
			setCurrentUpdateLanePriority(ReactFiberLane.SyncLanePriority)
		end

		local prevExecutionContext = executionContext
		executionContext = bit32.bor(executionContext, 32)
		local prevInteractions = mod.pushInteractions(root)

		ReactCurrentOwner.current = nil

		if ReactFeatureFlags.enableCommitTraversalTrims and bit32.band(
			bit32.bor(finishedWork.subtreeFlags, finishedWork.flags),
			ReactFiberFlags.Passive
		) ~= ReactFiberFlags.NoFlags and not rootDoesHavePassiveEffects then
			rootDoesHavePassiveEffects = true
			scheduleCallback(NormalSchedulerPriority, function()
				exports.flushPassiveEffects()
				return nil
			end)
		end

		focusedInstanceHandle = ReactFiberHostConfig.prepareForCommit(root.containerInfo)
		shouldFireAfterActiveInstanceBlur = false

		mod.commitBeforeMutationEffects(finishedWork)

		focusedInstanceHandle = nil

		if ReactFeatureFlags.enableProfilerTimer then
			ReactProfilerTimer.recordCommitTime()
		end

		mod.commitMutationEffects(finishedWork, root, renderPriorityLevel)

		if shouldFireAfterActiveInstanceBlur then
			ReactFiberHostConfig.afterActiveInstanceBlur()
		end
		ReactFiberHostConfig.resetAfterCommit(root.containerInfo)

		root.current = finishedWork

		if __DEV__ and enableDebugTracing then
			DebugTracing.logLayoutEffectsStarted(lanes)
		end

		if enableSchedulingProfiler then
			SchedulingProfiler.markLayoutEffectsStarted(lanes)
		end

		if __DEV__ then
			setCurrentDebugFiberInDEV(finishedWork)
			invokeGuardedCallback(
				nil,
				recursivelyCommitLayoutEffects,
				nil,
				finishedWork,
				root,
				exports.captureCommitPhaseError,
				exports.schedulePassiveEffectCallback
			)
			if hasCaughtError() then
				local err = clearCaughtError()
				captureCommitPhaseErrorOnRoot(finishedWork, finishedWork, err)
			end
			resetCurrentDebugFiberInDEV()
		else
			local ok
			local result
			if __YOLO__ then
				ok = true
				recursivelyCommitLayoutEffects(
					finishedWork,
					root,
					exports.captureCommitPhaseError,
					exports.schedulePassiveEffectCallback
				)
			else
				ok, result = xpcall(
					recursivelyCommitLayoutEffects,
					describeError,
					finishedWork,
					root,
					exports.captureCommitPhaseError,
					exports.schedulePassiveEffectCallback
				)
			end

			if not ok then
				captureCommitPhaseErrorOnRoot(finishedWork, finishedWork, result)
			end
		end

		if __DEV__ and enableDebugTracing then
			DebugTracing.logLayoutEffectsStopped()
		end

		if enableSchedulingProfiler then
			SchedulingProfiler.markLayoutEffectsStopped()
		end

		if
			(
				bit32.band(finishedWork.subtreeFlags, ReactFiberFlags.PassiveMask) ~= ReactFiberFlags.NoFlags
				or bit32.band(finishedWork.flags, ReactFiberFlags.PassiveMask) ~= ReactFiberFlags.NoFlags
			)
			and not rootDoesHavePassiveEffects
		then
			rootDoesHavePassiveEffects = true
			scheduleCallback(NormalSchedulerPriority, function()
				exports.flushPassiveEffects()
				return nil
			end)
		end

		requestPaint()

		if ReactFeatureFlags.enableSchedulerTracing then
			mod.popInteractions(prevInteractions)
		end
		executionContext = prevExecutionContext

		if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler and previousLanePriority ~= nil then
			setCurrentUpdateLanePriority(previousLanePriority)
		end
	else
		root.current = finishedWork

		if ReactFeatureFlags.enableProfilerTimer then
			ReactProfilerTimer.recordCommitTime()
		end
	end

	local rootDidHavePassiveEffects = rootDoesHavePassiveEffects

	if rootDoesHavePassiveEffects then
		rootDoesHavePassiveEffects = false
		rootWithPendingPassiveEffects = root
		pendingPassiveEffectsLanes = lanes
		pendingPassiveEffectsRenderPriority = renderPriorityLevel
	end

	local remainingLanes = root.pendingLanes

	if remainingLanes ~= ReactFiberLane.NoLanes then
		if ReactFeatureFlags.enableSchedulerTracing then
			if spawnedWorkDuringRender ~= nil then
				local expirationTimes = spawnedWorkDuringRender
				spawnedWorkDuringRender = nil
				for i = 1, #expirationTimes do
					scheduleInteractions(
						root,
						expirationTimes[i],
						root.memoizedInteractions
					)
				end
			end
			mod.schedulePendingInteractions(root, remainingLanes)
		end
	else
		legacyErrorBoundariesThatAlreadyFailed = nil
	end

	if __DEV__ and enableDoubleInvokingEffects and not rootDidHavePassiveEffects then
		commitDoubleInvokeEffectsInDEV(root.current, false)
	end

	if ReactFeatureFlags.enableSchedulerTracing and not rootDidHavePassiveEffects then
		mod.finishPendingInteractions(root, lanes)
	end

	if remainingLanes == SyncLane then
		if root == rootWithNestedUpdates then
			nestedUpdateCount += 1
		else
			nestedUpdateCount = 0
			rootWithNestedUpdates = root
		end
	else
		nestedUpdateCount = 0
	end

	onCommitRootDevTools(finishedWork.stateNode, renderPriorityLevel)

	if __DEV__ then
		onCommitRootTestSelector()
	end

	ensureRootIsScheduled(root, now())

	if hasUncaughtError then
		hasUncaughtError = false
		local error_ = firstUncaughtError
		firstUncaughtError = nil

		error(error_)
	end

	if bit32.band(executionContext, 8) ~= 0 then
		if __DEV__ and enableDebugTracing then
			DebugTracing.logCommitStopped()
		end

		if enableSchedulingProfiler then
			SchedulingProfiler.markCommitStopped(root)
		end

		return nil
	end

	flushSyncCallbackQueue()

	if __DEV__ and enableDebugTracing then
		DebugTracing.logCommitStopped()
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markCommitStopped(root)
	end

	return nil
end

function mod.commitBeforeMutationEffects(firstChild)
	local fiber = firstChild
	while fiber ~= nil do
		if fiber.deletions ~= nil then
			mod.commitBeforeMutationEffectsDeletions(fiber.deletions)
		end

		if
			fiber.child ~= nil
			and bit32.band(fiber.subtreeFlags, ReactFiberFlags.BeforeMutationMask) ~= ReactFiberFlags.NoFlags
		then
			mod.commitBeforeMutationEffects(fiber.child)
		end

		if ReactFeatureFlags.enableCommitTraversalTrims then
			if
				focusedInstanceHandle ~= nil
				or bit32.band(fiber.flags, ReactFiberFlags.Snapshot) ~= ReactFiberFlags.NoFlags
			then
				if __DEV__ then
					setCurrentDebugFiberInDEV(fiber)
					invokeGuardedCallback(
						nil,
						mod.commitBeforeMutationEffectsImpl,
						nil,
						fiber
					)
					if hasCaughtError() then
						local error_ = clearCaughtError()
						exports.captureCommitPhaseError(fiber, fiber.return_, error_)
					end
					resetCurrentDebugFiberInDEV()
				else
					local ok
					local error_
					if __YOLO__ then
						ok = true
						mod.commitBeforeMutationEffectsImpl(fiber)
					else
						ok, error_ = xpcall(
							mod.commitBeforeMutationEffectsImpl,
							describeError,
							fiber
						)
					end

					if not ok then
						exports.captureCommitPhaseError(fiber, fiber.return_, error_)
					end
				end
			end
		elseif __DEV__ then
			setCurrentDebugFiberInDEV(fiber)
			invokeGuardedCallback(
				nil,
				mod.commitBeforeMutationEffectsImpl,
				nil,
				fiber
			)
			if hasCaughtError() then
				local error_ = clearCaughtError()
				exports.captureCommitPhaseError(fiber, fiber.return_, error_)
			end
			resetCurrentDebugFiberInDEV()
		else
			local ok
			local error_
			if __YOLO__ then
				ok = true
				mod.commitBeforeMutationEffectsImpl(fiber)
			else
				ok, error_ = xpcall(mod.commitBeforeMutationEffectsImpl, describeError, fiber)
			end

			if not ok then
				exports.captureCommitPhaseError(fiber, fiber.return_, error_)
			end
		end

		fiber = fiber.sibling
	end
end

function mod.commitBeforeMutationEffectsImpl(fiber)
	local current = fiber.alternate
	local flags = fiber.flags

	if
		not shouldFireAfterActiveInstanceBlur
		and focusedInstanceHandle ~= nil
		and fiber.tag == ReactWorkTags.SuspenseComponent
		and ReactFiberCommitWork.isSuspenseBoundaryBeingHidden(current, fiber)
		and doesFiberContain(fiber, focusedInstanceHandle)
	then
		shouldFireAfterActiveInstanceBlur = true
		ReactFiberHostConfig.beforeActiveInstanceBlur()
	end

	if bit32.band(flags, ReactFiberFlags.Snapshot) ~= ReactFiberFlags.NoFlags then
		setCurrentDebugFiberInDEV(fiber)
		commitBeforeMutationEffectOnFiber(current, fiber)
		resetCurrentDebugFiberInDEV()
	end

	if
		not ReactFeatureFlags.enableCommitTraversalTrims
		and bit32.band(flags, ReactFiberFlags.Passive) ~= ReactFiberFlags.NoFlags
		and not rootDoesHavePassiveEffects
	then
		rootDoesHavePassiveEffects = true
		scheduleCallback(NormalSchedulerPriority, function()
			exports.flushPassiveEffects()
			return nil
		end)
	end
end

function mod.commitBeforeMutationEffectsDeletions(deletions)
	for i = 1, #deletions do
		local fiber = deletions[i]

		if doesFiberContain(fiber, focusedInstanceHandle) then
			shouldFireAfterActiveInstanceBlur = true
			ReactFiberHostConfig.beforeActiveInstanceBlur()
		end
	end
end

function mod.commitMutationEffects(firstChild, root, renderPriorityLevel)
	local fiber = firstChild
	while fiber ~= nil do
		local deletions = fiber.deletions
		if deletions ~= nil then
			for _, childToDelete in deletions do
				local ok, error_ = xpcall(
					commitDeletion,
					describeError,
					root,
					childToDelete,
					fiber,
					renderPriorityLevel
				)

				if not ok then
					exports.captureCommitPhaseError(childToDelete, fiber, error_)
				end
			end
		end

		if
			fiber.child ~= nil
			and bit32.band(fiber.subtreeFlags, ReactFiberFlags.MutationMask) ~= ReactFiberFlags.NoFlags
		then
			mod.commitMutationEffects(fiber.child, root, renderPriorityLevel)
		end

		if ReactFeatureFlags.enableCommitTraversalTrims then
			if bit32.band(fiber.flags, mod.MutationWorkFlags) ~= ReactFiberFlags.NoFlags then
				if __DEV__ then
					setCurrentDebugFiberInDEV(fiber)
					invokeGuardedCallback(
						nil,
						mod.commitMutationEffectsImpl,
						nil,
						fiber,
						root,
						renderPriorityLevel
					)
					if hasCaughtError() then
						local error_ = clearCaughtError()
						exports.captureCommitPhaseError(fiber, fiber.return_, error_)
					end
					resetCurrentDebugFiberInDEV()
				else
					local ok
					local result
					if __YOLO__ then
						ok = true
						mod.commitMutationEffectsImpl(fiber, root, renderPriorityLevel)
					else
						ok, result = xpcall(
							mod.commitMutationEffectsImpl,
							describeError,
							fiber,
							root,
							renderPriorityLevel
						)
					end

					if not ok then
						exports.captureCommitPhaseError(fiber, fiber.return_, result)
					end
				end
			end
		elseif __DEV__ then
			setCurrentDebugFiberInDEV(fiber)
			invokeGuardedCallback(
				nil,
				mod.commitMutationEffectsImpl,
				nil,
				fiber,
				root,
				renderPriorityLevel
			)
			if hasCaughtError() then
				local error_ = clearCaughtError()
				exports.captureCommitPhaseError(fiber, fiber.return_, error_)
			end
			resetCurrentDebugFiberInDEV()
		else
			local ok
			local result
			if __YOLO__ then
				ok = true
				mod.commitMutationEffectsImpl(fiber, root, renderPriorityLevel)
			else
				ok, result = xpcall(
					mod.commitMutationEffectsImpl,
					describeError,
					fiber,
					root,
					renderPriorityLevel
				)
			end

			if not ok then
				exports.captureCommitPhaseError(fiber, fiber.return_, result)
			end
		end

		fiber = fiber.sibling
	end
end

function mod.commitMutationEffectsImpl(fiber, root, renderPriorityLevel)
	local flags = fiber.flags

	if bit32.band(flags, ReactFiberFlags.Ref) ~= 0 then
		local current = fiber.alternate
		if current ~= nil then
			commitDetachRef(current)
		end
	end

	local primaryFlags = bit32.band(flags, bit32.bor(
		ReactFiberFlags.Placement,
		ReactFiberFlags.Update,
		ReactFiberFlags.Hydrating
	))

	if
		ReactFeatureFlags.enableCommitTraversalTrims
		and bit32.band(flags, ReactFiberFlags.HostUpdate) ~= ReactFiberFlags.NoFlags
	then
		primaryFlags = bit32.bor(primaryFlags, ReactFiberFlags.Update)
	end

	if primaryFlags == ReactFiberFlags.Placement then
		commitPlacement(fiber)

		fiber.flags = bit32.band(fiber.flags, bit32.bnot(ReactFiberFlags.Placement))
	elseif primaryFlags == ReactFiberFlags.PlacementAndUpdate then
		commitPlacement(fiber)

		fiber.flags = bit32.band(fiber.flags, bit32.bnot(ReactFiberFlags.Placement))

		local current = fiber.alternate
		commitWork(current, fiber)
	elseif primaryFlags == ReactFiberFlags.Update then
		local current = fiber.alternate
		commitWork(current, fiber)
	end
end

function mod.commitMutationEffectsDeletions(deletions, fiber, root, renderPriorityLevel)
	for _, childToDelete in deletions do
		local ok, error_ = xpcall(
			commitDeletion,
			describeError,
			root,
			childToDelete,
			fiber,
			renderPriorityLevel
		)

		if not ok then
			exports.captureCommitPhaseError(childToDelete, fiber, error_)
		end
	end
end

function exports.schedulePassiveEffectCallback()
	if not rootDoesHavePassiveEffects then
		rootDoesHavePassiveEffects = true
		scheduleCallback(NormalSchedulerPriority, function()
			exports.flushPassiveEffects()
			return nil
		end)
	end
end

local flushPassiveEffectsImpl
function exports.flushPassiveEffects()
	if pendingPassiveEffectsRenderPriority ~= NoSchedulerPriority then
		local priorityLevel
		if pendingPassiveEffectsRenderPriority > NormalSchedulerPriority then
			priorityLevel = NormalSchedulerPriority
		else
			priorityLevel = pendingPassiveEffectsRenderPriority
		end

		pendingPassiveEffectsRenderPriority = NoSchedulerPriority
		if ReactFeatureFlags.decoupleUpdatePriorityFromScheduler then
			local previousLanePriority = getCurrentUpdateLanePriority()

			setCurrentUpdateLanePriority(schedulerPriorityToLanePriority(priorityLevel))
			local ok, result

			if __YOLO__ then
				ok = true
				setCurrentUpdateLanePriority(schedulerPriorityToLanePriority(priorityLevel))
				result = runWithPriority(priorityLevel, flushPassiveEffectsImpl)
			else
				ok, result = xpcall(
					runWithPriority,
					describeError,
					priorityLevel,
					flushPassiveEffectsImpl
				)
			end

			setCurrentUpdateLanePriority(previousLanePriority)

			if not ok then
				error(result)
			end
			return result
		end
		return runWithPriority(priorityLevel, flushPassiveEffectsImpl)
	end

	return false
end

local function flushPassiveMountEffects(root, firstChild)
	local fiber = firstChild
	while fiber ~= nil do
		local prevProfilerOnStack

		if
			ReactFeatureFlags.enableProfilerTimer
			and ReactFeatureFlags.enableProfilerCommitHooks
			and fiber.tag == ReactWorkTags.Profiler
		then
			prevProfilerOnStack = nearestProfilerOnStack
			nearestProfilerOnStack = fiber
		end

		local primarySubtreeFlags = bit32.band(fiber.subtreeFlags, ReactFiberFlags.PassiveMask)

		if fiber.child ~= nil and primarySubtreeFlags ~= ReactFiberFlags.NoFlags then
			flushPassiveMountEffects(root, fiber.child)
		end

		if bit32.band(fiber.flags, ReactFiberFlags.Passive) ~= ReactFiberFlags.NoFlags then
			if __DEV__ then
				setCurrentDebugFiberInDEV(fiber)
				invokeGuardedCallback(nil, commitPassiveMountOnFiber, nil, root, fiber)
				if hasCaughtError() then
					local error_ = clearCaughtError()
					exports.captureCommitPhaseError(fiber, fiber.return_, error_)
				end
				resetCurrentDebugFiberInDEV()
			else
				local ok
				local error_
				if __YOLO__ then
					ok = true
					commitPassiveMountOnFiber(root, fiber)
				else
					ok, error_ = xpcall(commitPassiveMountOnFiber, describeError, root, fiber)
				end

				if not ok then
					exports.captureCommitPhaseError(fiber, fiber.return_, error_)
				end
			end
		end

		if
			ReactFeatureFlags.enableProfilerTimer
			and ReactFeatureFlags.enableProfilerCommitHooks
			and fiber.tag == ReactWorkTags.Profiler
		then
			if prevProfilerOnStack ~= nil then
				prevProfilerOnStack.stateNode.passiveEffectDuration += fiber.stateNode.passiveEffectDuration
			end

			nearestProfilerOnStack = prevProfilerOnStack
		end

		fiber = fiber.sibling
	end
end

function mod.commitPassiveMountEffectsOnFibers(root, fibers)
	for i = 1, #fibers do
		local fiber = fibers[i]
		if __DEV__ then
			setCurrentDebugFiberInDEV(fiber)
			invokeGuardedCallback(nil, commitPassiveMountOnFiber, nil, root, fiber)
			if hasCaughtError() then
				local error_ = clearCaughtError()
				exports.captureCommitPhaseError(fiber, fiber.return_, error_)
			end
			resetCurrentDebugFiberInDEV()
		else
			local ok
			local error_
			if __YOLO__ then
				ok = true
				commitPassiveMountOnFiber(root, fiber)
			else
				ok, error_ = xpcall(commitPassiveMountOnFiber, describeError, root, fiber)
			end

			if not ok then
				exports.captureCommitPhaseError(fiber, fiber.return_, error_)
			end
		end
	end
end

local function flushPassiveUnmountEffects(firstChild)
	local fiber = firstChild
	while fiber ~= nil do
		local deletions = fiber.deletions
		if deletions ~= nil then
			for i = 1, #deletions do
				local fiberToDelete = deletions[i]
				mod.flushPassiveUnmountEffectsInsideOfDeletedTree(fiberToDelete, fiber)

				if not (enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 2) then
					mod.detachFiberAfterEffects(fiberToDelete)
				end
			end

			if enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 1 then
				local previousFiber = fiber.alternate
				if previousFiber ~= nil then
					local detachedChild = previousFiber.child
					if detachedChild ~= nil then
						previousFiber.child = nil
						repeat
							local detachedSibling = detachedChild.sibling
							detachedChild.sibling = nil
							detachedChild = detachedSibling
						until detachedChild == nil
					end
				end
			end
		end

		local child = fiber.child
		if child ~= nil and bit32.band(fiber.subtreeFlags, ReactFiberFlags.PassiveMask) ~= ReactFiberFlags.NoFlags then
			flushPassiveUnmountEffects(child)
		end

		local primaryFlags = bit32.band(fiber.flags, ReactFiberFlags.Passive)
		if primaryFlags ~= ReactFiberFlags.NoFlags then
			setCurrentDebugFiberInDEV(fiber)
			commitPassiveUnmountOnFiber(fiber)
			resetCurrentDebugFiberInDEV()
		end

		fiber = fiber.sibling
	end
end

function mod.flushPassiveUnmountEffectsCollecting(firstChild, passiveFibers)
	local fiber = firstChild
	while fiber ~= nil do
		local deletions = fiber.deletions
		if deletions ~= nil then
			for i = 1, #deletions do
				local fiberToDelete = deletions[i]
				mod.flushPassiveUnmountEffectsInsideOfDeletedTree(fiberToDelete, fiber)

				if not (enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 2) then
					mod.detachFiberAfterEffects(fiberToDelete)
				end
			end

			if enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 1 then
				local previousFiber = fiber.alternate
				if previousFiber ~= nil then
					local detachedChild = previousFiber.child
					if detachedChild ~= nil then
						previousFiber.child = nil
						repeat
							local detachedSibling = detachedChild.sibling
							detachedChild.sibling = nil
							detachedChild = detachedSibling
						until detachedChild == nil
					end
				end
			end
		end

		local child = fiber.child
		if child ~= nil and bit32.band(fiber.subtreeFlags, ReactFiberFlags.PassiveMask) ~= ReactFiberFlags.NoFlags then
			mod.flushPassiveUnmountEffectsCollecting(child, passiveFibers)
		end

		local primaryFlags = bit32.band(fiber.flags, ReactFiberFlags.Passive)
		if primaryFlags ~= ReactFiberFlags.NoFlags then
			table.insert(passiveFibers, fiber)
			setCurrentDebugFiberInDEV(fiber)
			commitPassiveUnmountOnFiber(fiber)
			resetCurrentDebugFiberInDEV()
		end

		fiber = fiber.sibling
	end
end

function mod.flushPassiveUnmountEffectsInsideOfDeletedTree(fiberToDelete, nearestMountedAncestor)
	if
		bit32.band(fiberToDelete.subtreeFlags, ReactFiberFlags.PassiveStatic) ~= ReactFiberFlags.NoFlags
		or enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 2
	then
		local child = fiberToDelete.child
		while child ~= nil do
			local childSibling = child.sibling
			mod.flushPassiveUnmountEffectsInsideOfDeletedTree(
				child,
				nearestMountedAncestor
			)
			child = childSibling
		end
	end

	if bit32.band(fiberToDelete.flags, ReactFiberFlags.PassiveStatic) ~= ReactFiberFlags.NoFlags then
		setCurrentDebugFiberInDEV(fiberToDelete)
		commitPassiveUnmountInsideDeletedTreeOnFiber(
			fiberToDelete,
			nearestMountedAncestor
		)
		resetCurrentDebugFiberInDEV()
	end

	if enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 2 then
		mod.detachFiberAfterEffects(fiberToDelete)
	end
end

flushPassiveEffectsImpl = function(): boolean
	if rootWithPendingPassiveEffects == nil then
		return false
	end

	local root = rootWithPendingPassiveEffects
	local lanes = pendingPassiveEffectsLanes
	rootWithPendingPassiveEffects = nil
	pendingPassiveEffectsLanes = ReactFiberLane.NoLanes

	invariant(
		bit32.band(executionContext, 48) == 0,
		"Cannot flush passive effects while already rendering."
	)

	if __DEV__ and enableDebugTracing then
		DebugTracing.logPassiveEffectsStarted(lanes)
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markPassiveEffectsStarted(lanes)
	end

	local prevExecutionContext = executionContext
	executionContext = bit32.bor(executionContext, 32)
	local prevInteractions = mod.pushInteractions(root)

	if ReactFeatureFlags.enableCommitTraversalTrims then
		if ReactFeatureFlags.enableProfilerTimer and ReactFeatureFlags.enableProfilerCommitHooks then
			flushPassiveUnmountEffects(root.current)
			flushPassiveMountEffects(root, root.current)
		else
			local passiveFibers = mod.passiveMountFibers or {}
			mod.passiveMountFibers = nil
			mod.flushPassiveUnmountEffectsCollecting(root.current, passiveFibers)
			mod.commitPassiveMountEffectsOnFibers(root, passiveFibers)
			table.clear(passiveFibers)
			mod.passiveMountFibers = passiveFibers
		end
	else
		flushPassiveUnmountEffects(root.current)
		flushPassiveMountEffects(root, root.current)
	end

	if __DEV__ and enableDebugTracing then
		DebugTracing.logPassiveEffectsStopped()
	end

	if enableSchedulingProfiler then
		SchedulingProfiler.markPassiveEffectsStopped(root)
	end

	if __DEV__ and enableDoubleInvokingEffects then
		commitDoubleInvokeEffectsInDEV(root.current, true)
	end

	if ReactFeatureFlags.enableSchedulerTracing then
		mod.popInteractions(prevInteractions)
		mod.finishPendingInteractions(root, lanes)
	end

	executionContext = prevExecutionContext

	flushSyncCallbackQueue()

	if rootWithPendingPassiveEffects == nil then
		nestedPassiveUpdateCount = 0
	else
		nestedPassiveUpdateCount += 1
	end

	return true
end

function exports.isAlreadyFailedLegacyErrorBoundary(instance)
	return legacyErrorBoundariesThatAlreadyFailed ~= nil and legacyErrorBoundariesThatAlreadyFailed:has(instance)
end

function exports.markLegacyErrorBoundaryAsFailed(instance)
	if legacyErrorBoundariesThatAlreadyFailed == nil then
		legacyErrorBoundariesThatAlreadyFailed = Set.new({ instance })
	else
		legacyErrorBoundariesThatAlreadyFailed:add(instance)
	end
end

local function prepareToThrowUncaughtError(error_)
	if not hasUncaughtError then
		hasUncaughtError = true
		firstUncaughtError = error_
	end
end
exports.onUncaughtError = prepareToThrowUncaughtError

captureCommitPhaseErrorOnRoot = function(rootFiber, sourceFiber, error_)
	local errorInfo = createCapturedValue(error_, sourceFiber)

	local update = createRootErrorUpdate(rootFiber, errorInfo, SyncLane, exports.onUncaughtError)
	enqueueUpdate(rootFiber, update)
	local eventTime = exports.requestEventTime()
	local root = mod.markUpdateLaneFromFiberToRoot(rootFiber, SyncLane)
	if root ~= nil then
		markRootUpdated(root, SyncLane, eventTime)
		ensureRootIsScheduled(root, eventTime)
		mod.schedulePendingInteractions(root, SyncLane)
	end
end

function exports.captureCommitPhaseError(sourceFiber, nearestMountedAncestor, error_)
	if sourceFiber.tag == ReactWorkTags.HostRoot then
		captureCommitPhaseErrorOnRoot(sourceFiber, sourceFiber, error_)
		return
	end

	local fiber

	if skipUnmountedBoundaries then
		fiber = nearestMountedAncestor
	else
		fiber = sourceFiber.return_
	end

	while fiber ~= nil do
		if fiber.tag == ReactWorkTags.HostRoot then
			captureCommitPhaseErrorOnRoot(fiber, sourceFiber, error_)
			return
		end
		if fiber.tag == ReactWorkTags.ClassComponent then
			local ctor = fiber.type
			local instance = fiber.stateNode

			if
				typeof(ctor.getDerivedStateFromError) == "function"
				or typeof(instance.componentDidCatch) == "function"
					and not exports.isAlreadyFailedLegacyErrorBoundary(instance)
			then
				local errorInfo = createCapturedValue(error_, sourceFiber)
				local update = createClassErrorUpdate(fiber, errorInfo, SyncLane)
				enqueueUpdate(fiber, update)
				local eventTime = exports.requestEventTime()
				local root = mod.markUpdateLaneFromFiberToRoot(fiber, SyncLane)
				if root ~= nil then
					markRootUpdated(root, SyncLane, eventTime)
					ensureRootIsScheduled(root, eventTime)
					mod.schedulePendingInteractions(root, SyncLane)
				end
				return
			end
		end
		fiber = fiber.return_
	end
end

function exports.pingSuspendedRoot(root, wakeable, pingedLanes)
	local pingCache = root.pingCache
	if pingCache ~= nil then
		pingCache[wakeable] = nil
	end

	local eventTime = exports.requestEventTime()
	markRootPinged(root, pingedLanes, eventTime)

	if workInProgressRoot == root and isSubsetOfLanes(workInProgressRootRenderLanes, pingedLanes) then
		if
			workInProgressRootExitStatus == 4
			or workInProgressRootExitStatus == 3
				and includesOnlyRetries(workInProgressRootRenderLanes)
				and now() - globalMostRecentFallbackTime < 500
		then
			mod.prepareFreshStack(root, ReactFiberLane.NoLanes)
		else
			workInProgressRootPingedLanes = mergeLanes(workInProgressRootPingedLanes, pingedLanes)
		end
	end

	ensureRootIsScheduled(root, eventTime)
	mod.schedulePendingInteractions(root, pingedLanes)
end

function retryTimedOutBoundary(boundaryFiber, retryLane)
	if retryLane == ReactFiberLane.NoLane then
		retryLane = requestRetryLane(boundaryFiber)
	end

	local eventTime = exports.requestEventTime()
	local root = mod.markUpdateLaneFromFiberToRoot(boundaryFiber, retryLane)
	if root ~= nil then
		markRootUpdated(root, retryLane, eventTime)
		ensureRootIsScheduled(root, eventTime)
		mod.schedulePendingInteractions(root, retryLane)
	end
end

function exports.resolveRetryWakeable(boundaryFiber, wakeable)
	local retryLane = ReactFiberLane.NoLane

	local retryCache = boundaryFiber.stateNode

	if retryCache ~= nil then
		retryCache:delete(wakeable)
	end

	retryTimedOutBoundary(boundaryFiber, retryLane)
end

function jnd(timeElapsed: number): number
	if timeElapsed < 120 then
		return 120
	elseif timeElapsed < 480 then
		return 480
	elseif timeElapsed < 1080 then
		return 1080
	elseif timeElapsed < 1920 then
		return 1920
	elseif timeElapsed < 3000 then
		return 3000
	elseif timeElapsed < 4320 then
		return 4320
	end
	return math.ceil(timeElapsed / 1960) * 1960
end

function mod.checkForNestedUpdates()
	if nestedUpdateCount > 50 then
		nestedUpdateCount = 0
		rootWithNestedUpdates = nil
		invariant(
			false,
			"Maximum update depth exceeded. This can happen when a component repeatedly calls setState inside componentWillUpdate or componentDidUpdate. React limits the number of nested updates to prevent infinite loops."
		)
	end

	if __DEV__ and nestedPassiveUpdateCount > 50 then
		nestedPassiveUpdateCount = 0
		console.error(
			"Maximum update depth exceeded. This can happen when a component calls setState inside useEffect, but useEffect either doesn't have a dependency array, or one of the dependencies changes on every render."
		)
	end
end

function flushRenderPhaseStrictModeWarningsInDEV()
	if __DEV__ then
		ReactStrictModeWarnings.flushLegacyContextWarning()

		if ReactFeatureFlags.warnAboutDeprecatedLifecycles then
			ReactStrictModeWarnings.flushPendingUnsafeLifecycleWarnings()
		end
	end
end

function commitDoubleInvokeEffectsInDEV(fiber, hasPassiveEffects: boolean)
	if __DEV__ and enableDoubleInvokingEffects then
		setCurrentDebugFiberInDEV(fiber)
		invokeEffectsInDev(
			fiber,
			ReactFiberFlags.MountLayoutDev,
			invokeLayoutEffectUnmountInDEV
		)
		if hasPassiveEffects then
			invokeEffectsInDev(
				fiber,
				ReactFiberFlags.MountPassiveDev,
				invokePassiveEffectUnmountInDEV
			)
		end

		invokeEffectsInDev(
			fiber,
			ReactFiberFlags.MountLayoutDev,
			invokeLayoutEffectMountInDEV
		)
		if hasPassiveEffects then
			invokeEffectsInDev(
				fiber,
				ReactFiberFlags.MountPassiveDev,
				invokePassiveEffectMountInDEV
			)
		end
		resetCurrentDebugFiberInDEV()
	end
end

function invokeEffectsInDev(firstChild, fiberFlags, invokeEffectFn)
	if __DEV__ and enableDoubleInvokingEffects then
		local fiber = firstChild
		while fiber ~= nil do
			if fiber.child ~= nil and bit32.band(fiber.subtreeFlags, fiberFlags) ~= ReactFiberFlags.NoFlags then
				invokeEffectsInDev(fiber.child, fiberFlags, invokeEffectFn)
			end

			if bit32.band(fiber.flags, fiberFlags) ~= ReactFiberFlags.NoFlags then
				invokeEffectFn(fiber)
			end

			fiber = fiber.sibling
		end
	end
end

local didWarnStateUpdateForNotYetMountedComponent
function mod.warnAboutUpdateOnNotYetMountedFiberInDEV(fiber)
	if __DEV__ then
		if bit32.band(executionContext, 16) ~= 0 then
			return
		end

		if bit32.band(
			fiber.mode,
			bit32.bor(ReactTypeOfMode.BlockingMode, ReactTypeOfMode.ConcurrentMode)
		) == 0 then
			return
		end

		local tag = fiber.tag

		if
			tag ~= ReactWorkTags.IndeterminateComponent
			and tag ~= ReactWorkTags.HostRoot
			and tag ~= ReactWorkTags.ClassComponent
			and tag ~= ReactWorkTags.FunctionComponent
			and tag ~= ReactWorkTags.ForwardRef
			and tag ~= ReactWorkTags.MemoComponent
			and tag ~= ReactWorkTags.SimpleMemoComponent
			and tag ~= ReactWorkTags.Block
		then
			return
		end

		local componentName = getComponentName(fiber.type) or "ReactComponent"
		if didWarnStateUpdateForNotYetMountedComponent ~= nil then
			if didWarnStateUpdateForNotYetMountedComponent[componentName] then
				return
			end
			didWarnStateUpdateForNotYetMountedComponent[componentName] = true
		else
			didWarnStateUpdateForNotYetMountedComponent = { [componentName] = true }
		end

		local previousFiber = ReactCurrentFiber.current
		local ok, result = pcall(function()
			setCurrentDebugFiberInDEV(fiber)
			console.error(
				"Can't perform a React state update on a component that hasn't mounted yet. This indicates that you have a side-effect in your render function that asynchronously later calls tries to update the component. Move this work to useEffect instead."
			)
		end)

		if previousFiber then
			setCurrentDebugFiberInDEV(fiber)
		else
			resetCurrentDebugFiberInDEV()
		end

		if not ok then
			error(result)
		end
	end
end

if __DEV__ and ReactFeatureFlags.replayFailedUnitOfWorkWithInvokeGuardedCallback then
	function mod.beginWork(current, unitOfWork, lanes)
		local originalWorkInProgressCopy = ReactFiber.assignFiberPropertiesInDEV(nil, unitOfWork)

		local ok, result = xpcall(originalBeginWork, describeError, current, unitOfWork, lanes)
		if not ok then
			if result ~= nil and typeof(result) == "table" and typeof(result.andThen) == "function" then
				error(result)
			end

			resetContextDependencies()
			resetHooksAfterThrow() -- inferred equivalent call

			unwindInterruptedWork(unitOfWork)

			ReactFiber.assignFiberPropertiesInDEV(unitOfWork, originalWorkInProgressCopy)

			if
				ReactFeatureFlags.enableProfilerTimer
				and bit32.band(unitOfWork.mode, ReactTypeOfMode.ProfileMode) ~= 0
			then
				ReactProfilerTimer.startProfilerTimer(unitOfWork)
			end

			invokeGuardedCallback(nil, originalBeginWork, nil, current, unitOfWork, lanes)

			if hasCaughtError() then
				local replayError = clearCaughtError()

				error(replayError)
			else
				error(result)
			end
		end

		return result
	end
else
	mod.beginWork = originalBeginWork
end

local didWarnAboutUpdateInRender = false
local didWarnAboutUpdateInRenderForAnotherComponent
if __DEV__ then
	didWarnAboutUpdateInRenderForAnotherComponent = {}
end

function mod.warnAboutRenderPhaseUpdatesInDEV(fiber)
	if
		__DEV__
		and ReactCurrentFiber.isRendering
		and bit32.band(executionContext, 16) ~= 0
		and not getIsUpdatingOpaqueValueInRenderPhaseInDEV() -- inferred equivalent call
	then
		if
			fiber.tag == ReactWorkTags.FunctionComponent
			or fiber.tag == ReactWorkTags.ForwardRef
			or fiber.tag == ReactWorkTags.SimpleMemoComponent
		then
			local dedupeKey = workInProgress and getComponentName(workInProgress.type) or "Unknown"

			if didWarnAboutUpdateInRenderForAnotherComponent[dedupeKey] == nil then
				didWarnAboutUpdateInRenderForAnotherComponent[dedupeKey] = true
				local setStateComponentName = getComponentName(fiber.type) or "Unknown"

				console.error(
					"Cannot update a component (`%s`) while rendering a different component (`%s`). To locate the bad setState() call inside `%s`, follow the stack trace as described in https://reactjs.org/link/setstate-in-render",
					setStateComponentName,
					dedupeKey,
					dedupeKey
				)
			end
		elseif fiber.tag == ReactWorkTags.ClassComponent and not didWarnAboutUpdateInRender then
			console.error(
				"Cannot update during an existing state transition (such as within `render`). Render methods should be a pure function of props and state."
			)

			didWarnAboutUpdateInRender = true
		end
	end
end

exports.IsThisRendererActing = { current = false }

function exports.warnIfNotScopedWithMatchingAct(fiber)
	if
		__DEV__
		and ReactFiberHostConfig.warnsIfNotActing == true
		and IsSomeRendererActing.current == true
		and exports.IsThisRendererActing.current ~= true
	then
		local previousFiber = ReactCurrentFiber.current
		local ok, result = pcall(function()
			setCurrentDebugFiberInDEV(fiber)

			console.error(
				[[
It looks like you're using the wrong act() around your test interactions.
Be sure to use the matching version of act() corresponding to your renderer:

-- for react-roblox:
local React = require(Packages.React)
-- ...
React.TestUtils.act(function() ... end)

-- for react-test-renderer:
local TestRenderer = require(Packages.ReactTestRenderer)
-- ...
TestRenderer.act(function() ... end)]]
			)
		end)

		if previousFiber then
			setCurrentDebugFiberInDEV(fiber)
		else
			resetCurrentDebugFiberInDEV()
		end

		if not ok then
			error(result)
		end
	end
end

function exports.warnIfNotCurrentlyActingEffectsInDEV(fiber)
	if
		__DEV__
		and ReactFiberHostConfig.warnsIfNotActing == true
		and bit32.band(fiber.mode, ReactTypeOfMode.StrictMode) ~= ReactTypeOfMode.NoMode
		and IsSomeRendererActing.current == false
		and exports.IsThisRendererActing.current == false
	then
		console.error(
			"An update to %s ran an effect, but was not wrapped in act(...).\n\nWhen testing, code that causes React state updates should be wrapped into act(...):\n\nact(function()\n  --[[ fire events that update state ]]\nend)\n--[[ assert on the output ]]\n\nThis ensures that you're testing the behavior the user would see in the real client. Learn more at https://reactjs.org/link/wrap-tests-with-act",
			getComponentName(fiber.type)
		)
	end
end

function exports.warnIfNotCurrentlyActingUpdatesInDEV(fiber)
	if
		__DEV__
		and ReactFiberHostConfig.warnsIfNotActing == true
		and executionContext == 0
		and IsSomeRendererActing.current == false
		and exports.IsThisRendererActing.current == false
	then
		local ok, result = pcall(function()
			setCurrentDebugFiberInDEV(fiber)

			console.error(
				"An update to %s inside a test was not wrapped in act(...).\n\nWhen testing, code that causes React state updates should be wrapped into act(...):\n\nact(function()\n  --[[ fire events that update state ]]\nend)\n--[[ assert on the output ]]\n\nThis ensures that you're testing the behavior the user would see in the client application. Learn more at https://reactjs.org/link/wrap-tests-with-act",
				getComponentName(fiber.type)
			)
		end)

		if ReactCurrentFiberCurrent then
			setCurrentDebugFiberInDEV(fiber)
		else
			resetCurrentDebugFiberInDEV()
		end

		if ok then
			return result
		end
	end
end

local didWarnAboutUnmockedScheduler = false

function exports.warnIfUnmockedScheduler(fiber)
	if __DEV__ and didWarnAboutUnmockedScheduler == false and Scheduler.unstable_flushAllWithoutAsserting == nil then
		if
			bit32.band(fiber.mode, ReactTypeOfMode.BlockingMode) ~= 0
			or bit32.band(fiber.mode, ReactTypeOfMode.ConcurrentMode) ~= 0
		then
			didWarnAboutUnmockedScheduler = true

			console.error(
				[[
In Concurrent or Sync modes, the 'scheduler' module needs to be mocked to guarantee consistent behaviour across tests and client application. For example, with Jest: 
jest.mock('scheduler', function() return require(Packages.Scheduler).unstable_mock end)

For more info, visit https://reactjs.org/link/mock-scheduler]]
			)
		elseif ReactFeatureFlags.warnAboutUnmockedScheduler == true then
			didWarnAboutUnmockedScheduler = true

			console.error(
				[[
Starting from React v18, the 'scheduler' module will need to be mocked to guarantee consistent behaviour across tests and client applications. For example, with Jest: 
jest.mock('scheduler', function() return require(Packages.Scheduler).unstable_mock end)

For more info, visit https://reactjs.org/link/mock-scheduler]]
			)
		end
	end
end

function computeThreadID(root, p)
	return p * 1000 + root.interactionThreadID
end

function exports.markSpawnedWork(lane)
	if not ReactFeatureFlags.enableSchedulerTracing then
		return
	end
	if spawnedWorkDuringRender == nil then
		spawnedWorkDuringRender = { lane }
	else
		table.insert(spawnedWorkDuringRender, lane)
	end
end

function scheduleInteractions(root, lane, interactions)
	if not ReactFeatureFlags.enableSchedulerTracing then
		return
	end

	if interactions.size > 0 then
		local pendingInteractionMap = root.pendingInteractionMap
		local pendingInteractions = pendingInteractionMap:get(lane)
		if pendingInteractions ~= nil then
			interactions:forEach(function(interaction)
				if not pendingInteractions:has(interaction) then
					interaction.__count += 1
				end

				pendingInteractions:add(interaction)
			end)
		else
			pendingInteractionMap:set(lane, Set.new(interactions))

			for _, interaction in interactions do
				interaction.__count += 1
			end
		end

		local subscriber = __subscriberRef.current
		if subscriber ~= nil then
			local threadID = computeThreadID(root, lane)
			subscriber.onWorkScheduled(interactions, threadID)
		end
	end
end

function mod.schedulePendingInteractions(root, lane)
	if not ReactFeatureFlags.enableSchedulerTracing then
		return
	end

	scheduleInteractions(root, lane, __interactionsRef.current)
end

function mod.startWorkOnPendingInteractions(root, lanes)
	if not ReactFeatureFlags.enableSchedulerTracing then
		return
	end

	local interactions = Set.new()
	root.pendingInteractionMap:forEach(function(scheduledInteractions, scheduledLane)
		if includesSomeLane(lanes, scheduledLane) then
			scheduledInteractions:forEach(function(p)
				interactions:add(p)
			end)
		end
	end)

	root.memoizedInteractions = interactions

	if interactions.size > 0 then
		local subscriber = __subscriberRef.current
		if subscriber ~= nil then
			local threadID = computeThreadID(root, lanes)

			local ok, error_ = xpcall(subscriber.onWorkStarted, describeError, interactions, threadID)
			if not ok then
				scheduleCallback(ImmediateSchedulerPriority, function()
					error(error_)
				end)
			end
		end
	end
end

function mod.finishPendingInteractions(root, committedLanes)
	-- never runs, left out: computeThreadID(..), xpcall(..)
	if not ReactFeatureFlags.enableSchedulerTracing then
		return
	end

	local remainingLanesAfterCommit = root.pendingLanes
	local subscriber
	subscriber = nil

	local pendingInteractionMap = root.pendingInteractionMap
	pendingInteractionMap:forEach(function(scheduledInteractions, lane)
		if not includesSomeLane(remainingLanesAfterCommit, lane) then
			pendingInteractionMap:delete(lane)
			scheduledInteractions:forEach(function(interaction)
				interaction.__count -= 1

				if subscriber ~= nil and interaction.__count == 0 then
					local ok_, error__ = xpcall(
						subscriber.onInteractionScheduledWorkCompleted,
						describeError,
						interaction
					)

					if not ok_ then
						scheduleCallback(ImmediateSchedulerPriority, function()
							error(error__)
						end)
					end
				end
			end)
		end
	end)
end

local isFlushingAct = false
local isInsideThisAct = false

local flushMockScheduler = Scheduler.unstable_flushAllWithoutAsserting
local isSchedulerMocked = typeof(flushMockScheduler) == "function"

local function flushActWork()
	if flushMockScheduler ~= nil then
		local prevIsFlushing = isFlushingAct
		isFlushingAct = true
		local ok, result = xpcall(flushMockScheduler, describeError)

		isFlushingAct = prevIsFlushing

		if ok then
			return result
		end

		error(result)
	else
		local prevIsFlushing = isFlushingAct
		isFlushingAct = true

		local ok, result = xpcall(function()
			local didFlushWork = false
			while exports.flushPassiveEffects() do
				didFlushWork = true
			end
			return didFlushWork
		end, describeError)

		isFlushingAct = prevIsFlushing

		if ok then
			return result
		end

		error(result)
	end
end

local function flushWorkAndMicroTasks(onDone)
	local ok, result = xpcall(flushActWork, describeError)
	if ok then
		ok, result = xpcall(enqueueTask, describeError, function()
			if flushActWork() then
				flushWorkAndMicroTasks(onDone)
			else
				onDone()
			end
		end)
	end

	if not ok then
		onDone(result)
	end
end

function exports.act(callback)
	if not __DEV__ and not ReactGlobals.__ROACT_17_MOCK_SCHEDULER__ and didWarnAboutUsingActInProd == false then
		didWarnAboutUsingActInProd = true

		console.error(
			"act(...) is not supported in production builds of React, and might not behave as expected."
		)
	end

	local previousActingUpdatesScopeDepth = actingUpdatesScopeDepth
	actingUpdatesScopeDepth += 1

	local previousIsSomeRendererActing = IsSomeRendererActing.current
	local previousIsThisRendererActing = exports.IsThisRendererActing.current
	local previousIsInsideThisAct = isInsideThisAct
	IsSomeRendererActing.current = true
	exports.IsThisRendererActing.current = true
	isInsideThisAct = true

	local function onDone() -- 6 equivalent calls inferred from this helper
		actingUpdatesScopeDepth -= 1
		IsSomeRendererActing.current = previousIsSomeRendererActing
		exports.IsThisRendererActing.current = previousIsThisRendererActing
		isInsideThisAct = previousIsInsideThisAct
		if __DEV__ and actingUpdatesScopeDepth > previousActingUpdatesScopeDepth then
			console.error(
				"You seem to have overlapping act() calls, this is not supported. Be sure to await previous act() calls before making a new one. "
			)
		end
	end

	local ok, result = xpcall(exports.batchedUpdates, describeError, callback)
	if not ok then
		onDone() -- inferred equivalent call
		error(result)
	end

	if result ~= nil and typeof(result) == "table" and typeof(result.andThen) == "function" then
		local called = false
		if __DEV__ and typeof(Promise) ~= nil then
			Promise.resolve():andThen(function() end):andThen(function()
				if called == false then
					console.error(
						"You called act(Promise.new(function() --[[ ... ]] end)) without :await() or :expect(). This could lead to unexpected testing behaviour, interleaving multiple act calls and mixing their scopes. You should - act(function() Promise.new(function() --[[ ... ]] end):await() end);"
					)
				end
			end)
		end

		return {
			andThen = function(self, resolve, reject)
				called = true
				return result:andThen(function()
					if
						actingUpdatesScopeDepth > 1
						or isSchedulerMocked == true and previousIsSomeRendererActing == true
					then
						onDone() -- inferred equivalent call

						resolve()
						return
					end

					flushWorkAndMicroTasks(function(err)
						onDone() -- inferred equivalent call
						if err then
							reject(err)
						else
							resolve()
						end
					end)
				end, function(err)
					onDone() -- inferred equivalent call
					reject(err)
				end)
			end,
		}
	end
	if __DEV__ and result ~= nil then
		console.error(
			"The callback passed to act(...) function must return nil, or a Promise. You returned %s",
			tostring(result)
		)
	end

	local flushOk, flushResult = xpcall(function()
		if actingUpdatesScopeDepth == 1 and (isSchedulerMocked == false or previousIsSomeRendererActing == false) then
			flushActWork()
		end

		onDone() -- inferred equivalent call
	end, describeError)

	if not flushOk then
		onDone() -- inferred equivalent call
		error(flushResult)
	end

	return {
		andThen = function(self, resolve, reject_)
			if __DEV__ then
				console.error(
					"Do not await the result of calling act(...) with sync logic, it is not a Promise."
				)
			end
			resolve()
		end,
	}
end

function mod.detachFiberAfterEffects(fiber)
	if enableNewTreeCleanupPath then
		local alternate = fiber.alternate
		if alternate ~= nil then
			fiber.alternate = nil
			mod.detachFiberAfterEffects(alternate)
		end
	end

	if enableNewTreeCleanupPath and deletedTreeCleanUpLevel >= 2 then
		fiber.child = nil
		fiber.deletions = nil
		fiber.sibling = nil

		if __DEV__ then
			fiber._debugOwner = nil
		end

		if deletedTreeCleanUpLevel >= 3 then
			fiber.return_ = nil
			fiber.dependencies = nil
			fiber.memoizedProps = nil
			fiber.memoizedState = nil
			fiber.pendingProps = nil
			fiber.stateNode = nil

			fiber.updateQueue = nil
		end
	else
		fiber.child = nil
		fiber.deletions = nil
		fiber.dependencies = nil
		fiber.memoizedProps = nil
		fiber.memoizedState = nil
		fiber.pendingProps = nil
		fiber.sibling = nil
		fiber.stateNode = nil
		fiber.updateQueue = nil

		if __DEV__ then
			fiber._debugOwner = nil
		end
	end
end

-- Functions the bytecode holds but nothing creates:
do
	local message -- captured from code that is gone
	local function unused()
		error(message)
	end
end

return exports