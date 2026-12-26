-- 42 of 44 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: updateHostRoot, the main chunk

local function unimplemented(message: string) -- 1 equivalent call inferred from this helper
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. tostring(message))
	error("FIXME (roblox): " .. message .. " is unimplemented", 2)
end

local Packages = script.Parent.Parent

local Shared = require(Packages.Shared)
local console = Shared.console
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local inspect = LuauPolyfill.util.inspect

local __DEV__ = require(Packages.ReactGlobals).__DEV__

local __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ = require(Packages.ReactGlobals).__DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__
local __COMPAT_WARNINGS__ = require(Packages.ReactGlobals).__COMPAT_WARNINGS__

require(Packages.Shared)

require(Packages.React)

require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

require(script.Parent["ReactFiberSuspenseComponent.new"])

local ReactFiberSuspenseContextnew = require(script.Parent["ReactFiberSuspenseContext.new"])

require(script.Parent.ReactFiberOffscreenComponent)

local checkPropTypes = require(Packages.Shared).checkPropTypes

local ReactWorkTags = require(script.Parent.ReactWorkTags)

local FunctionComponent = ReactWorkTags.FunctionComponent
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local HostComponent = ReactWorkTags.HostComponent
local HostText = ReactWorkTags.HostText
local HostPortal = ReactWorkTags.HostPortal
local ForwardRef = ReactWorkTags.ForwardRef
local Fragment = ReactWorkTags.Fragment
local Mode = ReactWorkTags.Mode
local ContextProvider = ReactWorkTags.ContextProvider
local ContextConsumer = ReactWorkTags.ContextConsumer
local Profiler = ReactWorkTags.Profiler
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local SuspenseListComponent = ReactWorkTags.SuspenseListComponent
local MemoComponent = ReactWorkTags.MemoComponent
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local LazyComponent = ReactWorkTags.LazyComponent
local IncompleteClassComponent = ReactWorkTags.IncompleteClassComponent

local OffscreenComponent = ReactWorkTags.OffscreenComponent
local LegacyHiddenComponent = ReactWorkTags.LegacyHiddenComponent
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local NoFlags = ReactFiberFlags.NoFlags
local StaticMask = ReactFiberFlags.StaticMask
local PerformedWork = ReactFiberFlags.PerformedWork
local Placement = ReactFiberFlags.Placement
local Hydrating = ReactFiberFlags.Hydrating
local ContentReset = ReactFiberFlags.ContentReset
local DidCapture = ReactFiberFlags.DidCapture

local Ref = ReactFiberFlags.Ref
local Deletion = ReactFiberFlags.Deletion
local ForceUpdateForLegacySuspense = ReactFiberFlags.ForceUpdateForLegacySuspense
local ReactSharedInternals = require(Packages.Shared).ReactSharedInternals
local ReactFeatureFlags = require(Packages.Shared).ReactFeatureFlags

local debugRenderPhaseSideEffectsForStrictMode = ReactFeatureFlags.debugRenderPhaseSideEffectsForStrictMode
local disableLegacyContext = ReactFeatureFlags.disableLegacyContext
local disableModulePatternComponents = ReactFeatureFlags.disableModulePatternComponents
local enableProfilerTimer = ReactFeatureFlags.enableProfilerTimer
local enableSchedulerTracing = ReactFeatureFlags.enableSchedulerTracing
local enableSuspenseServerRenderer = ReactFeatureFlags.enableSuspenseServerRenderer

local warnAboutDefaultPropsOnFunctionComponents = ReactFeatureFlags.warnAboutDefaultPropsOnFunctionComponents

local invariant = require(Packages.Shared).invariant
local describeError = require(Packages.Shared).describeError
local shallowEqual = require(Packages.Shared).shallowEqual
local getComponentName = require(Packages.Shared).getComponentName
local ReactSymbols = require(Packages.Shared).ReactSymbols
local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE
local getIteratorFn = ReactSymbols.getIteratorFn
local ReactStrictModeWarnings = require(script.Parent["ReactStrictModeWarnings.new"])
local ReactCurrentFiber = require(script.Parent.ReactCurrentFiber)

local getCurrentFiberOwnerNameInDevOrNull = ReactCurrentFiber.getCurrentFiberOwnerNameInDevOrNull
local setIsRendering = ReactCurrentFiber.setIsRendering
local ReactFiberHotReloadingnew = require(script.Parent["ReactFiberHotReloading.new"])

local resolveFunctionForHotReloading = ReactFiberHotReloadingnew.resolveFunctionForHotReloading

local resolveForwardRefForHotReloading = ReactFiberHotReloadingnew.resolveForwardRefForHotReloading

local resolveClassForHotReloading = ReactFiberHotReloadingnew.resolveClassForHotReloading

local ReactChildFibernew = require(script.Parent["ReactChildFiber.new"])
local mountChildFibers = ReactChildFibernew.mountChildFibers
local reconcileChildFibers = ReactChildFibernew.reconcileChildFibers
local cloneChildFibers = ReactChildFibernew.cloneChildFibers
local ReactUpdateQueuenew = require(script.Parent["ReactUpdateQueue.new"])
local processUpdateQueue = ReactUpdateQueuenew.processUpdateQueue
local cloneUpdateQueue = ReactUpdateQueuenew.cloneUpdateQueue
local initializeUpdateQueue = ReactUpdateQueuenew.initializeUpdateQueue
local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local ConcurrentMode = ReactTypeOfMode.ConcurrentMode
local NoMode = ReactTypeOfMode.NoMode
local ProfileMode = ReactTypeOfMode.ProfileMode
local StrictMode = ReactTypeOfMode.StrictMode
local BlockingMode = ReactTypeOfMode.BlockingMode
local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)
local shouldSetTextContent = ReactFiberHostConfig.shouldSetTextContent
local isSuspenseInstancePending = ReactFiberHostConfig.isSuspenseInstancePending
local isSuspenseInstanceFallback = ReactFiberHostConfig.isSuspenseInstanceFallback
local registerSuspenseInstanceRetry = ReactFiberHostConfig.registerSuspenseInstanceRetry
local supportsHydration = ReactFiberHostConfig.supportsHydration

local ReactFiberHostContextnew = require(script.Parent["ReactFiberHostContext.new"])
local pushHostContext = ReactFiberHostContextnew.pushHostContext
local pushHostContainer = ReactFiberHostContextnew.pushHostContainer
local suspenseStackCursor = ReactFiberSuspenseContextnew.suspenseStackCursor
local hasSuspenseContext = ReactFiberSuspenseContextnew.hasSuspenseContext
local ForceSuspenseFallback = ReactFiberSuspenseContextnew.ForceSuspenseFallback
local addSubtreeSuspenseContext = ReactFiberSuspenseContextnew.addSubtreeSuspenseContext

local InvisibleParentSuspenseContext = ReactFiberSuspenseContextnew.InvisibleParentSuspenseContext
local pushSuspenseContext = ReactFiberSuspenseContextnew.pushSuspenseContext

local setDefaultShallowSuspenseContext = ReactFiberSuspenseContextnew.setDefaultShallowSuspenseContext

local ReactFiberNewContextnew = require(script.Parent["ReactFiberNewContext.new"])
local propagateContextChange = ReactFiberNewContextnew.propagateContextChange
local readContext = ReactFiberNewContextnew.readContext
local calculateChangedBits = ReactFiberNewContextnew.calculateChangedBits

local prepareToReadContext = ReactFiberNewContextnew.prepareToReadContext
local pushProvider = ReactFiberNewContextnew.pushProvider

local lazyRefs = {
	renderWithHooksRef = nil,
	bailoutHooksRef = nil,
	shouldSuspendRef = nil,
}

local function shouldSuspend(fiber) -- 1 equivalent call inferred from this helper
	if not lazyRefs.shouldSuspendRef then
		lazyRefs.shouldSuspendRef = require(script.Parent.ReactFiberReconciler).shouldSuspend
	end
	return lazyRefs.shouldSuspendRef(fiber)
end

local function initReactFiberHooks() -- 2 equivalent calls inferred from this helper
	local ReactFiberHooks = require(script.Parent["ReactFiberHooks.new"])
	lazyRefs.renderWithHooksRef = ReactFiberHooks.renderWithHooks
	lazyRefs.bailoutHooksRef = ReactFiberHooks.bailoutHooks
end

local function renderWithHooks(...)
	if not lazyRefs.renderWithHooksRef then
		initReactFiberHooks() -- inferred equivalent call
	end
	return lazyRefs.renderWithHooksRef(...)
end

local function bailoutHooks(...)
	if not lazyRefs.bailoutHooksRef then
		initReactFiberHooks() -- inferred equivalent call
	end
	return lazyRefs.bailoutHooksRef(...)
end

local stopProfilerTimerIfRunning = require(script.Parent["ReactProfilerTimer.new"]).stopProfilerTimerIfRunning
local ReactFiberContextnew = require(script.Parent["ReactFiberContext.new"])
local getMaskedContext = ReactFiberContextnew.getMaskedContext
local getUnmaskedContext = ReactFiberContextnew.getUnmaskedContext
local hasLegacyContextChanged = ReactFiberContextnew.hasContextChanged
local pushLegacyContextProvider = ReactFiberContextnew.pushContextProvider
local isLegacyContextProvider = ReactFiberContextnew.isContextProvider
local pushTopLevelContextObject = ReactFiberContextnew.pushTopLevelContextObject
local invalidateContextProvider = ReactFiberContextnew.invalidateContextProvider

local ReactFiberHydrationContextnew = require(script.Parent["ReactFiberHydrationContext.new"])
local resetHydrationState = ReactFiberHydrationContextnew.resetHydrationState
local enterHydrationState = ReactFiberHydrationContextnew.enterHydrationState

local reenterHydrationStateFromDehydratedSuspenseInstance = ReactFiberHydrationContextnew.reenterHydrationStateFromDehydratedSuspenseInstance

local tryToClaimNextHydratableInstance = ReactFiberHydrationContextnew.tryToClaimNextHydratableInstance
local warnIfHydrating = ReactFiberHydrationContextnew.warnIfHydrating

local ReactFiberClassComponentnew = require(script.Parent["ReactFiberClassComponent.new"])
local adoptClassInstance = ReactFiberClassComponentnew.adoptClassInstance
local applyDerivedStateFromProps = ReactFiberClassComponentnew.applyDerivedStateFromProps
local constructClassInstance = ReactFiberClassComponentnew.constructClassInstance
local mountClassInstance = ReactFiberClassComponentnew.mountClassInstance
local resumeMountClassInstance = ReactFiberClassComponentnew.resumeMountClassInstance
local updateClassInstance = ReactFiberClassComponentnew.updateClassInstance

local resolveDefaultProps = require(script.Parent["ReactFiberLazyComponent.new"]).resolveDefaultProps
local ReactFibernew = require(script.Parent["ReactFiber.new"])
local resolveLazyComponentTag = ReactFibernew.resolveLazyComponentTag
local createFiberFromFragment = ReactFibernew.createFiberFromFragment
local createFiberFromOffscreen = ReactFibernew.createFiberFromOffscreen

local createFiberFromTypeAndProps = ReactFibernew.createFiberFromTypeAndProps
local isSimpleFunctionComponent = ReactFibernew.isSimpleFunctionComponent
local createWorkInProgress = ReactFibernew.createWorkInProgress
local ReactFiberWorkLoopnew = require(script.Parent["ReactFiberWorkLoop.new"])
local pushRenderLanes = ReactFiberWorkLoopnew.pushRenderLanes
local markSpawnedWork = ReactFiberWorkLoopnew.markSpawnedWork
local retryDehydratedSuspenseBoundary = ReactFiberWorkLoopnew.retryDehydratedSuspenseBoundary
local scheduleUpdateOnFiber = ReactFiberWorkLoopnew.scheduleUpdateOnFiber
local renderDidSuspendDelayIfPossible = ReactFiberWorkLoopnew.renderDidSuspendDelayIfPossible
local getWorkInProgressRoot = ReactFiberWorkLoopnew.getWorkInProgressRoot
local getExecutionContext = ReactFiberWorkLoopnew.getExecutionContext
local RetryAfterError = ReactFiberWorkLoopnew.RetryAfterError
local NoContext = ReactFiberWorkLoopnew.NoContext

local Schedule_tracing_wrap

local setWorkInProgressVersion = require(script.Parent["ReactMutableSource.new"]).setWorkInProgressVersion

local markSkippedUpdateLanes = require(script.Parent.ReactFiberWorkInProgress).markSkippedUpdateLanes
local ConsolePatchingDev = require(Packages.Shared).ConsolePatchingDev
local disableLogs = ConsolePatchingDev.disableLogs
local reenableLogs = ConsolePatchingDev.reenableLogs

local ReactCurrentOwner = ReactSharedInternals.ReactCurrentOwner

local exports = {}

local bailoutOnAlreadyFinishedWork, updateFunctionComponent

local didReceiveUpdate = false

local DidWarn = {
	didWarnAboutBadClass = {},
	didWarnAboutModulePatternComponent = {},
	didWarnAboutContextTypeOnFunctionComponent = {},
	didWarnAboutGetDerivedStateOnFunctionComponent = {},
	didWarnAboutFunctionRefs = {},
	didWarnAboutDefaultPropsOnFunctionComponent = {},
}

local updateSimpleMemoComponent

if __DEV__ then
	DidWarn.didWarnAboutBadClass = {}
	DidWarn.didWarnAboutModulePatternComponent = {}
	DidWarn.didWarnAboutContextTypeOnFunctionComponent = {}
	DidWarn.didWarnAboutGetDerivedStateOnFunctionComponent = {}
	DidWarn.didWarnAboutFunctionRefs = {}
	exports.didWarnAboutReassigningProps = false

	DidWarn.didWarnAboutDefaultPropsOnFunctionComponent = {}
end

local function reconcileChildren(current, workInProgress, nextChildren, renderLanes) -- 1 equivalent call inferred from this helper
	if current == nil then
		workInProgress.child = mountChildFibers(workInProgress, nil, nextChildren, renderLanes)
	elseif ReactFeatureFlags.enableWorkLoopTrims then
		local child = reconcileChildFibers(
			workInProgress,
			current.child,
			nextChildren,
			renderLanes
		)
		if child ~= nil or workInProgress.child ~= nil then
			workInProgress.child = child
		end
	else
		workInProgress.child = reconcileChildFibers(
			workInProgress,
			current.child,
			nextChildren,
			renderLanes
		)
	end
end

local function forceUnmountCurrentAndReconcile(current, workInProgress, nextChildren, renderLanes) -- 1 equivalent call inferred from this helper
	workInProgress.child = reconcileChildFibers(workInProgress, current.child, nil, renderLanes)

	workInProgress.child = reconcileChildFibers(workInProgress, nil, nextChildren, renderLanes)
end

local function updateForwardRef(current, workInProgress, Component, nextProps, renderLanes)
	if
		(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
		and workInProgress.type ~= workInProgress.elementType
	then
		local innerPropTypes = Component.propTypes
		local validateProps = Component.validateProps
		if innerPropTypes or validateProps then
			checkPropTypes(
				innerPropTypes,
				validateProps,
				nextProps,
				"prop",
				getComponentName(Component)
			)
		end
	end

	local render = Component.render
	local ref = workInProgress.ref

	prepareToReadContext(
		workInProgress,
		renderLanes,
		exports.markWorkInProgressReceivedUpdate
	)
	local nextChildren

	if __DEV__ then
		ReactCurrentOwner.current = workInProgress
		setIsRendering(true)

		nextChildren = renderWithHooks(current, workInProgress, render, nextProps, ref, renderLanes)

		if debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
			disableLogs()
			local ok, result = xpcall(
				renderWithHooks,
				describeError,
				current,
				workInProgress,
				render,
				nextProps,
				ref,
				renderLanes
			)

			if ok then
				nextChildren = result
			end

			reenableLogs()

			if not ok then
				error(result)
			end
		end
		setIsRendering(false)
	else
		nextChildren = renderWithHooks(current, workInProgress, render, nextProps, ref, renderLanes)
	end

	if current ~= nil and not didReceiveUpdate then
		bailoutHooks(current, workInProgress, renderLanes)
		return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)
	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

local function updateMemoComponent(current, workInProgress, Component, nextProps, updateLanes, renderLanes)
	if current == nil then
		local type_ = Component.type

		if isSimpleFunctionComponent(type_) and Component.compare == nil and Component.defaultProps == nil then
			local resolvedType = type_
			if __DEV__ then
				resolvedType = resolveFunctionForHotReloading(type_)
			end

			workInProgress.tag = SimpleMemoComponent
			workInProgress.type = resolvedType
			if __DEV__ then
				validateFunctionComponentInDev(workInProgress, type_)
			end
			return updateSimpleMemoComponent(
				current,
				workInProgress,
				resolvedType,
				nextProps,
				updateLanes,
				renderLanes
			)
		end
		if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
			local innerPropTypes
			local validateProps

			if type(type_) == "table" then
				innerPropTypes = type_.propTypes
				validateProps = type_.validateProps
			end

			if innerPropTypes or validateProps then
				checkPropTypes(
					innerPropTypes,
					validateProps,
					nextProps,
					"prop",
					getComponentName(type_)
				)
			end
		end

		local child = createFiberFromTypeAndProps(
			Component.type,
			nil,
			nextProps,
			workInProgress,
			workInProgress.mode,
			renderLanes
		)
		child.ref = workInProgress.ref
		child.return_ = workInProgress
		workInProgress.child = child
		return child
	end

	if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		local type_ = Component.type

		local innerPropTypes
		local validateProps

		if type(type_) == "table" then
			innerPropTypes = type_.propTypes
			validateProps = type_.validateProps
		end

		if innerPropTypes or validateProps then
			checkPropTypes(
				innerPropTypes,
				validateProps,
				nextProps,
				"prop",
				getComponentName(type_)
			)
		end
	end

	local currentChild = current.child
	if not ReactFiberLane.includesSomeLane(updateLanes, renderLanes) then
		local prevProps = currentChild.memoizedProps

		local compare = Component.compare
		if compare == nil then
			compare = shallowEqual
		end
		if compare(prevProps, nextProps) and current.ref == workInProgress.ref then
			return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
		end
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)
	local newChild = createWorkInProgress(currentChild, nextProps)
	newChild.ref = workInProgress.ref
	newChild.return_ = workInProgress
	workInProgress.child = newChild
	return newChild
end

function updateSimpleMemoComponent(current, workInProgress, Component, nextProps, updateLanes, renderLanes)
	if
		(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
		and workInProgress.type ~= workInProgress.elementType
	then
		local outerMemoType = workInProgress.elementType
		if outerMemoType["$$typeof"] == REACT_LAZY_TYPE then
			local payload = outerMemoType._payload
			local init = outerMemoType._init
			local ok, result = xpcall(init, describeError, payload)
			local outerMemoType = if ok then result else nil
			local outerPropTypes
			local validateProps

			if outerMemoType ~= nil and type(outerMemoType) == "table" then
				outerPropTypes = outerMemoType.propTypes

				validateProps = outerMemoType.validateProps
			end

			if outerPropTypes or validateProps then
				checkPropTypes(
					outerPropTypes,
					validateProps,
					nextProps,
					"prop",
					getComponentName(outerMemoType)
				)
			end
		end
	end

	if current ~= nil then
		local prevProps = current.memoizedProps

		local preventBailout = true
		if __DEV__ then
			preventBailout = workInProgress.type == current.type
		end

		if shallowEqual(prevProps, nextProps) and current.ref == workInProgress.ref and preventBailout then
			didReceiveUpdate = false
			if not ReactFiberLane.includesSomeLane(renderLanes, updateLanes) then
				workInProgress.lanes = current.lanes
				return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
			elseif bit32.band(current.flags, ForceUpdateForLegacySuspense) ~= NoFlags then
				didReceiveUpdate = true
			end
		end
	end
	return updateFunctionComponent(
		current,
		workInProgress,
		Component,
		nextProps,
		renderLanes
	)
end

local function updateOffscreenComponent(current, workInProgress, renderLanes)
	local nextProps = workInProgress.pendingProps
	local nextChildren = nextProps.children

	local prevState
	if current ~= nil then
		prevState = current.memoizedState
	end

	if nextProps.mode == "hidden" or nextProps.mode == "unstable-defer-without-hiding" then
		if bit32.band(workInProgress.mode, ConcurrentMode) == NoMode then
			workInProgress.memoizedState = { baseLanes = ReactFiberLane.NoLanes }

			pushRenderLanes(workInProgress, renderLanes)
		else
			if not ReactFiberLane.includesSomeLane(renderLanes, ReactFiberLane.OffscreenLane) then
				local nextBaseLanes

				if prevState ~= nil then
					local prevBaseLanes = prevState.baseLanes
					nextBaseLanes = ReactFiberLane.mergeLanes(prevBaseLanes, renderLanes)
				else
					nextBaseLanes = renderLanes
				end

				if enableSchedulerTracing then
					markSpawnedWork(ReactFiberLane.OffscreenLane)
				end

				workInProgress.childLanes = ReactFiberLane.laneToLanes(ReactFiberLane.OffscreenLane)
				workInProgress.lanes = workInProgress.childLanes

				workInProgress.memoizedState = { baseLanes = nextBaseLanes }

				pushRenderLanes(workInProgress, nextBaseLanes)
				return nil
			end

			workInProgress.memoizedState = { baseLanes = ReactFiberLane.NoLanes }

			local subtreeRenderLanes = renderLanes

			if prevState ~= nil then
				subtreeRenderLanes = prevState.baseLanes
			end

			pushRenderLanes(workInProgress, subtreeRenderLanes)
		end
	else
		local subtreeRenderLanes

		if prevState ~= nil then
			subtreeRenderLanes = ReactFiberLane.mergeLanes(
				prevState.baseLanes,
				renderLanes
			)

			workInProgress.memoizedState = nil
		else
			subtreeRenderLanes = renderLanes
		end
		pushRenderLanes(workInProgress, subtreeRenderLanes)
	end

	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

function updateFragment(current, workInProgress, renderLanes)
	local nextChildren = workInProgress.pendingProps
	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

function updateMode(current, workInProgress, renderLanes)
	local nextChildren = workInProgress.pendingProps.children
	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

function updateProfiler(current, workInProgress, renderLanes)
	if enableProfilerTimer then
		local stateNode = workInProgress.stateNode
		stateNode.effectDuration = 0
		stateNode.passiveEffectDuration = 0
	end
	local nextProps = workInProgress.pendingProps
	local nextChildren = nextProps.children
	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

local function markRef(current, workInProgress) -- 2 equivalent calls inferred from this helper
	local ref = workInProgress.ref
	if current == nil and ref ~= nil or current ~= nil and current.ref ~= ref then
		workInProgress.flags = bit32.bor(workInProgress.flags, Ref)
	end
end

function updateFunctionComponent(current, workInProgress, Component, nextProps, renderLanes)
	if
		(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
		and type(Component) ~= "function"
		and workInProgress.type ~= workInProgress.elementType
	then
		local innerPropTypes
		local validateProps

		if type(Component) == "table" then
			innerPropTypes = Component.propTypes
			validateProps = Component.validateProps
		end

		if innerPropTypes or validateProps then
			checkPropTypes(
				innerPropTypes,
				validateProps,
				nextProps,
				"prop",
				getComponentName(Component)
			)
		end
	end

	local context
	if not disableLegacyContext then
		local unmaskedContext = getUnmaskedContext(workInProgress, Component, true)
		context = getMaskedContext(workInProgress, unmaskedContext)
	end

	prepareToReadContext(
		workInProgress,
		renderLanes,
		exports.markWorkInProgressReceivedUpdate
	)
	local nextChildren

	if __DEV__ then
		ReactCurrentOwner.current = workInProgress
		setIsRendering(true)
		nextChildren = renderWithHooks(
			current,
			workInProgress,
			Component,
			nextProps,
			context,
			renderLanes
		)

		if debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
			disableLogs()
			local ok, result = xpcall(
				renderWithHooks,
				describeError,
				current,
				workInProgress,
				Component,
				nextProps,
				context,
				renderLanes
			)

			reenableLogs()
			if ok then
				nextChildren = result
			else
				error(result)
			end
		end
		setIsRendering(false)
	else
		nextChildren = renderWithHooks(
			current,
			workInProgress,
			Component,
			nextProps,
			context,
			renderLanes
		)
	end

	if current ~= nil and not didReceiveUpdate then
		bailoutHooks(current, workInProgress, renderLanes)
		return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)
	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

local function updateClassComponent(current, workInProgress, Component, nextProps, renderLanes)
	if
		(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
		and workInProgress.type ~= workInProgress.elementType
	then
		local innerPropTypes = Component.propTypes
		local validateProps = Component.validateProps
		if innerPropTypes or validateProps then
			checkPropTypes(
				innerPropTypes,
				validateProps,
				nextProps,
				"prop",
				getComponentName(Component)
			)
		end
	end

	local hasContext

	if isLegacyContextProvider(Component) then
		hasContext = true
		pushLegacyContextProvider(workInProgress)
	else
		hasContext = false
	end

	prepareToReadContext(
		workInProgress,
		renderLanes,
		exports.markWorkInProgressReceivedUpdate
	)

	local instance = workInProgress.stateNode
	local shouldUpdate

	if instance == nil then
		if current ~= nil then
			current.alternate = nil
			workInProgress.alternate = nil

			workInProgress.flags = bit32.bor(workInProgress.flags, Placement)
		end

		constructClassInstance(workInProgress, Component, nextProps)
		mountClassInstance(workInProgress, Component, nextProps, renderLanes)
		shouldUpdate = true
	elseif current == nil then
		shouldUpdate = resumeMountClassInstance(workInProgress, Component, nextProps, renderLanes)
	else
		shouldUpdate = updateClassInstance(
			current,
			workInProgress,
			Component,
			nextProps,
			renderLanes
		)
	end
	local nextUnitOfWork = finishClassComponent(
		current,
		workInProgress,
		Component,
		shouldUpdate,
		hasContext,
		renderLanes
	)
	if __DEV__ then
		local inst = workInProgress.stateNode
		if shouldUpdate and inst.props ~= nextProps then
			if not exports.didWarnAboutReassigningProps then
				console.error(
					"It looks like %s is reassigning its own `this.props` while rendering. This is not supported and can lead to confusing bugs.",
					getComponentName(workInProgress.type) or "a component"
				)
			end
			exports.didWarnAboutReassigningProps = true
		end
	end
	return nextUnitOfWork
end

function finishClassComponent(
	current,
	workInProgress,
	Component,
	shouldUpdate: boolean,
	hasContext: boolean,
	renderLanes
)
	markRef(current, workInProgress) -- inferred equivalent call

	local didCaptureError = bit32.band(workInProgress.flags, DidCapture) ~= NoFlags

	if not shouldUpdate and not didCaptureError then
		if hasContext then
			invalidateContextProvider(workInProgress, Component, false)
		end

		return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
	end

	local instance = workInProgress.stateNode

	ReactCurrentOwner.current = workInProgress
	local nextChildren

	if
		didCaptureError
		and (Component.getDerivedStateFromError == nil or type(Component.getDerivedStateFromError) ~= "function")
	then
		nextChildren = nil

		if enableProfilerTimer then
			stopProfilerTimerIfRunning(workInProgress)
		end
	elseif __DEV__ then
		setIsRendering(true)

		nextChildren = instance:render()

		if debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
			disableLogs()

			local ok, result = xpcall(instance.render, describeError, instance)

			reenableLogs()
			if not ok then
				error(result)
			end
		end
		setIsRendering(false)
	else
		nextChildren = instance:render()
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)
	if current ~= nil and didCaptureError then
		forceUnmountCurrentAndReconcile(current, workInProgress, nextChildren, renderLanes) -- inferred equivalent call
	else
		reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	end

	workInProgress.memoizedState = instance.state

	if hasContext then
		invalidateContextProvider(workInProgress, Component, true)
	end

	return workInProgress.child
end

local function pushHostRootContext(workInProgress) -- 2 equivalent calls inferred from this helper
	local root = workInProgress.stateNode
	if root.pendingContext then
		pushTopLevelContextObject(
			workInProgress,
			root.pendingContext,
			root.pendingContext ~= root.context
		)
	elseif root.context then
		pushTopLevelContextObject(workInProgress, root.context, false)
	end
	pushHostContainer(workInProgress, root.containerInfo)
end

local function updateHostRoot(current, workInProgress, renderLanes)
	pushHostRootContext(workInProgress) -- inferred equivalent call
	local updateQueue = workInProgress.updateQueue
	invariant(
		current ~= nil and updateQueue ~= nil,
		"If the root does not have an updateQueue, we should have already bailed out. This error is likely caused by a bug in React. Please file an issue."
	)

	local pendingProps = workInProgress.pendingProps
	local memoizedState = workInProgress.memoizedState
	local element
	if memoizedState ~= nil then
		element = memoizedState.element
	end
	cloneUpdateQueue(current, workInProgress)
	processUpdateQueue(workInProgress, pendingProps, nil, renderLanes)
	local memoizedState2 = workInProgress.memoizedState

	local memoizedStateElement = memoizedState2.element
	if memoizedStateElement == element then
		resetHydrationState()
		return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
	end
	local stateNode = workInProgress.stateNode
	if stateNode.hydrate and enterHydrationState(workInProgress) then
		if supportsHydration then
			local mutableSourceEagerHydrationData = stateNode.mutableSourceEagerHydrationData
			if mutableSourceEagerHydrationData ~= nil then
				for i = 1, #mutableSourceEagerHydrationData, 2 do
					local entry = mutableSourceEagerHydrationData[i]
					local entry2 = mutableSourceEagerHydrationData[i + 1]
					setWorkInProgressVersion(entry, entry2)
				end
			end
		end

		local child = mountChildFibers(workInProgress, nil, memoizedStateElement, renderLanes)
		workInProgress.child = child

		local currentChild = child

		while currentChild do
			currentChild.flags = bit32.bor(bit32.band(currentChild.flags, bit32.bnot(Placement)), Hydrating)
			currentChild = currentChild.sibling
		end
	else
		reconcileChildren(current, workInProgress, memoizedStateElement, renderLanes)
		resetHydrationState()
	end
	return workInProgress.child
end

local function updateHostComponent(current, workInProgress, renderLanes)
	pushHostContext(workInProgress)

	if current == nil then
		tryToClaimNextHydratableInstance(workInProgress)
	end

	local type_ = workInProgress.type
	local nextProps = workInProgress.pendingProps
	local prevProps
	if current ~= nil then
		prevProps = current.memoizedProps
	end

	local nextChildren = nextProps.children
	local isDirectTextChild = shouldSetTextContent(type_, nextProps)

	if isDirectTextChild then
		nextChildren = nil
	elseif prevProps ~= nil and shouldSetTextContent(type_, prevProps) then
		workInProgress.flags = bit32.bor(workInProgress.flags, ContentReset)
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)
	markRef(current, workInProgress) -- inferred equivalent call

	reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	return workInProgress.child
end

local function updateHostText(current, workInProgress) -- 1 equivalent call inferred from this helper
	if current == nil then
		tryToClaimNextHydratableInstance(workInProgress)
	end

	return nil
end

local function mountLazyComponent(_current, workInProgress, elementType, updateLanes, renderLanes)
	if _current ~= nil then
		_current.alternate = nil
		workInProgress.alternate = nil

		workInProgress.flags = bit32.bor(workInProgress.flags, Placement)
	end

	local props = workInProgress.pendingProps

	local payload = elementType._payload
	local init = elementType._init
	local Component = init(payload)

	workInProgress.type = Component
	workInProgress.tag = resolveLazyComponentTag(Component)
	local resolvedTag = workInProgress.tag
	local resolvedProps = resolveDefaultProps(Component, props)

	if resolvedTag == FunctionComponent then
		if __DEV__ then
			validateFunctionComponentInDev(workInProgress, Component)
			Component = resolveFunctionForHotReloading(Component)
			workInProgress.type = Component
		end
		local child = updateFunctionComponent(
			nil,
			workInProgress,
			Component,
			resolvedProps,
			renderLanes
		)
		return child
	elseif resolvedTag == ClassComponent then
		if __DEV__ then
			Component = resolveClassForHotReloading(Component)
			workInProgress.type = Component
		end
		local child = updateClassComponent(
			nil,
			workInProgress,
			Component,
			resolvedProps,
			renderLanes
		)
		return child
	elseif resolvedTag == ForwardRef then
		if __DEV__ then
			Component = resolveForwardRefForHotReloading(Component)
			workInProgress.type = Component
		end

		local child = updateForwardRef(nil, workInProgress, Component, resolvedProps, renderLanes)
		return child
	elseif resolvedTag == MemoComponent then
		if
			(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
			and workInProgress.type ~= workInProgress.elementType
		then
			local outerPropTypes = Component.propTypes
			local validateProps = Component.validateProps
			if outerPropTypes or validateProps then
				checkPropTypes(
					outerPropTypes,
					validateProps,
					resolvedProps,
					"prop",
					getComponentName(Component)
				)
			end
		end

		local child = updateMemoComponent(
			nil,
			workInProgress,
			Component,
			resolveDefaultProps(Component.type, resolvedProps),
			updateLanes,
			renderLanes
		)
		return child
	end

	local hint = ""
	if __DEV__ then
		if Component ~= nil and type(Component) == "table" and Component["$$typeof"] == REACT_LAZY_TYPE then
			hint = " Did you wrap a component in React.lazy() more than once?"
		elseif type(Component) == "table" and Component["$$typeof"] == nil then
			hint = "\n" .. inspect(Component)
		end
	end

	invariant(
		false,
		"Element type is invalid. Received a promise that resolves to: %s. Lazy element type must resolve to a class or function.%s",
		tostring(Component),
		hint
	)

	return nil
end

function mountIncompleteClassComponent(_current, workInProgress, Component, nextProps, renderLanes)
	if _current ~= nil then
		_current.alternate = nil
		workInProgress.alternate = nil

		workInProgress.flags = bit32.bor(workInProgress.flags, Placement)
	end

	workInProgress.tag = ClassComponent

	local hasContext

	if isLegacyContextProvider(Component) then
		hasContext = true
		pushLegacyContextProvider(workInProgress)
	else
		hasContext = false
	end
	prepareToReadContext(
		workInProgress,
		renderLanes,
		exports.markWorkInProgressReceivedUpdate
	)

	constructClassInstance(workInProgress, Component, nextProps)
	mountClassInstance(workInProgress, Component, nextProps, renderLanes)

	return finishClassComponent(
		nil,
		workInProgress,
		Component,
		true,
		hasContext,
		renderLanes
	)
end

local function mountIndeterminateComponent(current, workInProgress, Component, renderLanes)
	if current ~= nil then
		current.alternate = nil
		workInProgress.alternate = nil

		workInProgress.flags = bit32.bor(workInProgress.flags, Placement)
	end

	local props = workInProgress.pendingProps
	local context
	if not disableLegacyContext then
		local unmaskedContext = getUnmaskedContext(workInProgress, Component, false)
		context = getMaskedContext(workInProgress, unmaskedContext)
	end

	prepareToReadContext(
		workInProgress,
		renderLanes,
		exports.markWorkInProgressReceivedUpdate
	)

	local value

	if __DEV__ then
		if type(Component) == "table" and type(Component.render) == "function" then
			local componentName = getComponentName(Component) or "Unknown"

			if not DidWarn.didWarnAboutBadClass[componentName] then
				console.error(
					"The <%s /> component appears to have a render method, but doesn't extend React.Component. This is likely to cause errors. Change %s to extend React.Component instead.",
					componentName,
					componentName
				)
				DidWarn.didWarnAboutBadClass[componentName] = true
			end
		end

		if bit32.band(workInProgress.mode, StrictMode) ~= 0 then
			ReactStrictModeWarnings.recordLegacyContextWarning(workInProgress)
		end

		setIsRendering(true)
		ReactCurrentOwner.current = workInProgress

		value = renderWithHooks(nil, workInProgress, Component, props, context, renderLanes)
		setIsRendering(false)
	else
		value = renderWithHooks(nil, workInProgress, Component, props, context, renderLanes)
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)

	local typeofValue = type(value)

	if
		__DEV__
		and value ~= nil
		and typeofValue == "table"
		and type(value.render) == "function"
		and value["$$typeof"] == nil
	then
		local componentName = getComponentName(Component) or "Unknown"
		if not DidWarn.didWarnAboutModulePatternComponent[componentName] then
			console.error(
				"The <%s /> component appears to be a function component that returns a class instance. Change %s to a class that extends React.Component instead. ",
				componentName,
				componentName
			)

			DidWarn.didWarnAboutModulePatternComponent[componentName] = true
		end
	end

	if
		not disableModulePatternComponents
		and value ~= nil
		and typeofValue == "table"
		and type(value.render) == "function"
		and value["$$typeof"] == nil
	then
		if __DEV__ then
			local componentName = getComponentName(Component) or "Unknown"
			if not DidWarn.didWarnAboutModulePatternComponent[componentName] then
				console.error(
					"The <%s /> component appears to be a function component that returns a class instance. "
						.. "Change %s to a class that extends React.Component instead. " .. componentName,
					componentName
				)

				DidWarn.didWarnAboutModulePatternComponent[componentName] = true
			end
		end

		workInProgress.tag = ClassComponent

		workInProgress.memoizedState = nil
		workInProgress.updateQueue = nil

		local hasContext

		if isLegacyContextProvider(Component) then
			hasContext = true
			pushLegacyContextProvider(workInProgress)
		else
			hasContext = false
		end

		workInProgress.memoizedState = value.state

		initializeUpdateQueue(workInProgress)

		local getDerivedStateFromProps
		if type(Component) ~= "function" then
			getDerivedStateFromProps = Component.getDerivedStateFromProps
		end
		if getDerivedStateFromProps ~= nil and type(getDerivedStateFromProps) == "function" then
			applyDerivedStateFromProps(
				workInProgress,
				Component,
				getDerivedStateFromProps,
				props
			)
		end

		adoptClassInstance(workInProgress, value)
		mountClassInstance(workInProgress, Component, props, renderLanes)
		return finishClassComponent(
			nil,
			workInProgress,
			Component,
			true,
			hasContext,
			renderLanes
		)
	end

	workInProgress.tag = FunctionComponent
	if __DEV__ then
		if disableLegacyContext and Component.contextTypes then
			console.error(
				"%s uses the legacy contextTypes API which is no longer supported. Use React.createContext() with React.useContext() instead.",
				getComponentName(Component) or "Unknown"
			)
		end

		if debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
			disableLogs()
			local ok, result = xpcall(
				renderWithHooks,
				describeError,
				nil,
				workInProgress,
				Component,
				props,
				context,
				renderLanes
			)

			reenableLogs()
			if ok then
				value = result
			else
				error(result)
			end
		end
	end
	reconcileChildren(nil, workInProgress, value, renderLanes) -- inferred equivalent call
	if __DEV__ then
		validateFunctionComponentInDev(workInProgress, Component)
	end
	return workInProgress.child
end

function validateFunctionComponentInDev(workInProgress, Component)
	if __DEV__ then
		if workInProgress.ref ~= nil then
			local info = ""
			local ownerName = getCurrentFiberOwnerNameInDevOrNull()
			if ownerName then
				info ..= "\n\nCheck the render method of `" .. ownerName .. "`."
			end

			local warningKey = ownerName or workInProgress._debugID or ""
			local debugSource = workInProgress._debugSource
			if debugSource then
				warningKey = debugSource.fileName .. ":" .. debugSource.lineNumber
			end
			if not DidWarn.didWarnAboutFunctionRefs[warningKey] then
				DidWarn.didWarnAboutFunctionRefs[warningKey] = true
				console.error(
					"Function components cannot be given refs. Attempts to access this ref will fail. Did you mean to use React.forwardRef()?%s",
					info
				)
			end
		end

		if
			warnAboutDefaultPropsOnFunctionComponents
			and type(Component) ~= "function"
			and Component.defaultProps ~= nil
		then
			local componentName = getComponentName(Component) or "Unknown"

			if not DidWarn.didWarnAboutDefaultPropsOnFunctionComponent[componentName] then
				console.error(
					"%s: Support for defaultProps will be removed from function components in a future major release.",
					componentName
				)
				DidWarn.didWarnAboutDefaultPropsOnFunctionComponent[componentName] = true
			end
		end

		if
			type(Component) ~= "function"
			and Component.getDerivedStateFromProps ~= nil
			and type(Component.getDerivedStateFromProps) == "function"
		then
			local componentName = getComponentName(Component) or "Unknown"

			if not DidWarn.didWarnAboutGetDerivedStateOnFunctionComponent[componentName] then
				console.error(
					"%s: Function components do not support getDerivedStateFromProps.",
					componentName
				)
				DidWarn.didWarnAboutGetDerivedStateOnFunctionComponent[componentName] = true
			end
		end

		if
			type(Component) ~= "function"
			and Component.contextType ~= nil
			and type(Component.contextType) == "table"
		then
			local componentName = getComponentName(Component) or "Unknown"

			if not DidWarn.didWarnAboutContextTypeOnFunctionComponent[componentName] then
				console.error(
					"%s: Function components do not support contextType.",
					componentName
				)
				DidWarn.didWarnAboutContextTypeOnFunctionComponent[componentName] = true
			end
		end
	end
end

local SUSPENDED_MARKER = {
	dehydrated = nil,
	retryLane = ReactFiberLane.NoLane,
}

local function mountSuspenseOffscreenState(baseLanes) -- 5 equivalent calls inferred from this helper
	return { baseLanes = baseLanes }
end

local function updateSuspenseOffscreenState(prevOffscreenState, renderLanes) -- 2 equivalent calls inferred from this helper
	return {
		baseLanes = ReactFiberLane.mergeLanes(prevOffscreenState.baseLanes, renderLanes),
	}
end

local function shouldRemainOnFallback(suspenseContext, current, workInProgress, renderLanes) -- 1 equivalent call inferred from this helper
	if current ~= nil and current.memoizedState == nil then
		return false
	end

	return hasSuspenseContext(suspenseContext, ForceSuspenseFallback)
end

local function getRemainingWorkInPrimaryTree(current, renderLanes) -- 2 equivalent calls inferred from this helper
	return ReactFiberLane.removeLanes(current.childLanes, renderLanes)
end

local updateSuspensePrimaryChildren
local mountDehydratedSuspenseComponent
local mountSuspensePrimaryChildren
local updateSuspenseFallbackChildren
local updateDehydratedSuspenseComponent

local function updateSuspenseComponent(current, workInProgress, renderLanes)
	local nextProps = workInProgress.pendingProps

	if __DEV__ and shouldSuspend(workInProgress) then -- inferred equivalent call
		workInProgress.flags = bit32.bor(workInProgress.flags, DidCapture)
	end

	local suspenseContext = suspenseStackCursor.current

	local showFallback = false
	local didSuspend = bit32.band(workInProgress.flags, DidCapture) ~= NoFlags

	if didSuspend or shouldRemainOnFallback(suspenseContext, current) then -- inferred equivalent call
		showFallback = true
		workInProgress.flags = bit32.band(workInProgress.flags, bit32.bnot(DidCapture))
	elseif
		(current == nil or current.memoizedState ~= nil)
		and nextProps.fallback ~= nil
		and nextProps.unstable_avoidThisFallback ~= true
	then
		suspenseContext = addSubtreeSuspenseContext(
			suspenseContext,
			InvisibleParentSuspenseContext
		)
	end

	suspenseContext = setDefaultShallowSuspenseContext(suspenseContext)

	pushSuspenseContext(workInProgress, suspenseContext)

	if current == nil then
		if nextProps.fallback ~= nil then
			tryToClaimNextHydratableInstance(workInProgress)

			if enableSuspenseServerRenderer then
				local suspenseState = workInProgress.memoizedState
				if suspenseState ~= nil then
					local dehydrated = suspenseState.dehydrated
					if dehydrated ~= nil then
						return mountDehydratedSuspenseComponent(
							workInProgress,
							dehydrated,
							renderLanes
						)
					end
				end
			end
		end

		local nextPrimaryChildren = nextProps.children
		local nextFallbackChildren = nextProps.fallback
		if showFallback then
			local fallbackFragment = mountSuspenseFallbackChildren(
				workInProgress,
				nextPrimaryChildren,
				nextFallbackChildren,
				renderLanes
			)
			local primaryChildFragment = workInProgress.child
			primaryChildFragment.memoizedState = mountSuspenseOffscreenState(renderLanes) -- inferred equivalent call
			workInProgress.memoizedState = SUSPENDED_MARKER
			return fallbackFragment
		end
		if nextProps.unstable_expectedLoadTime ~= nil and type(nextProps.unstable_expectedLoadTime) == "number" then
			local fallbackFragment = mountSuspenseFallbackChildren(
				workInProgress,
				nextPrimaryChildren,
				nextFallbackChildren,
				renderLanes
			)
			local primaryChildFragment = workInProgress.child
			primaryChildFragment.memoizedState = mountSuspenseOffscreenState(renderLanes) -- inferred equivalent call
			workInProgress.memoizedState = SUSPENDED_MARKER

			workInProgress.lanes = ReactFiberLane.SomeRetryLane
			if enableSchedulerTracing then
				markSpawnedWork(ReactFiberLane.SomeRetryLane)
			end
			return fallbackFragment
		end
		return mountSuspensePrimaryChildren(
			workInProgress,
			nextPrimaryChildren,
			renderLanes
		)
	end

	local prevState = current.memoizedState
	if prevState ~= nil then
		if enableSuspenseServerRenderer then
			local dehydrated = prevState.dehydrated

			if dehydrated ~= nil then
				if not didSuspend then
					return updateDehydratedSuspenseComponent(
						current,
						workInProgress,
						dehydrated,
						prevState,
						renderLanes
					)
				end
				if workInProgress.memoizedState ~= nil then
					workInProgress.child = current.child

					workInProgress.flags = bit32.bor(workInProgress.flags, DidCapture)
					return nil
				end

				local nextPrimaryChildren = nextProps.children
				local nextFallbackChildren = nextProps.fallback

				local fallbackChildFragment = mountSuspenseFallbackAfterRetryWithoutHydrating(
					current,
					workInProgress,
					nextPrimaryChildren,
					nextFallbackChildren,
					renderLanes
				)
				local primaryChildFragment = workInProgress.child
				primaryChildFragment.memoizedState = mountSuspenseOffscreenState(renderLanes) -- inferred equivalent call

				workInProgress.memoizedState = SUSPENDED_MARKER
				return fallbackChildFragment
			end
		end

		if showFallback then
			local nextFallbackChildren = nextProps.fallback
			local nextPrimaryChildren = nextProps.children
			local fallbackChildFragment = updateSuspenseFallbackChildren(
				current,
				workInProgress,
				nextPrimaryChildren,
				nextFallbackChildren,
				renderLanes
			)
			local primaryChildFragment = workInProgress.child
			local prevOffscreenState = current.child.memoizedState

			if prevOffscreenState == nil then
				primaryChildFragment.memoizedState = mountSuspenseOffscreenState(renderLanes) -- inferred equivalent call
			else
				primaryChildFragment.memoizedState = updateSuspenseOffscreenState(prevOffscreenState, renderLanes) -- inferred equivalent call
			end

			primaryChildFragment.childLanes = getRemainingWorkInPrimaryTree(current, renderLanes) -- inferred equivalent call

			workInProgress.memoizedState = SUSPENDED_MARKER
			return fallbackChildFragment
		end
		local nextPrimaryChildren = nextProps.children
		local primaryChildFragment = updateSuspensePrimaryChildren(
			current,
			workInProgress,
			nextPrimaryChildren,
			renderLanes
		)
		workInProgress.memoizedState = nil
		return primaryChildFragment
	end

	if showFallback then
		local nextFallbackChildren = nextProps.fallback
		local nextPrimaryChildren = nextProps.children
		local fallbackChildFragment = updateSuspenseFallbackChildren(
			current,
			workInProgress,
			nextPrimaryChildren,
			nextFallbackChildren,
			renderLanes
		)
		local primaryChildFragment = workInProgress.child
		local prevOffscreenState = current.child.memoizedState

		if prevOffscreenState == nil then
			primaryChildFragment.memoizedState = mountSuspenseOffscreenState(renderLanes) -- inferred equivalent call
		else
			primaryChildFragment.memoizedState = updateSuspenseOffscreenState(prevOffscreenState, renderLanes) -- inferred equivalent call
		end

		primaryChildFragment.childLanes = getRemainingWorkInPrimaryTree(current, renderLanes) -- inferred equivalent call

		workInProgress.memoizedState = SUSPENDED_MARKER
		return fallbackChildFragment
	end

	local nextPrimaryChildren = nextProps.children
	local primaryChildFragment = updateSuspensePrimaryChildren(
		current,
		workInProgress,
		nextPrimaryChildren,
		renderLanes
	)
	workInProgress.memoizedState = nil
	return primaryChildFragment
end

function mountSuspensePrimaryChildren(workInProgress, primaryChildren, renderLanes)
	local mode = workInProgress.mode
	local primaryChildProps = {
		mode = "visible",
		children = primaryChildren,
	}

	local primaryChildFragment = createFiberFromOffscreen(primaryChildProps, mode, renderLanes, nil)
	primaryChildFragment.return_ = workInProgress
	workInProgress.child = primaryChildFragment
	return primaryChildFragment
end

function mountSuspenseFallbackChildren(workInProgress, primaryChildren, fallbackChildren, renderLanes)
	local mode = workInProgress.mode
	local progressedPrimaryFragment = workInProgress.child

	local primaryChildProps = {
		mode = "hidden",
		children = primaryChildren,
	}
	local primaryChildFragment, fallbackChildFragment

	if bit32.band(mode, BlockingMode) == NoMode and progressedPrimaryFragment ~= nil then
		primaryChildFragment = progressedPrimaryFragment
		primaryChildFragment.childLanes = ReactFiberLane.NoLanes
		primaryChildFragment.pendingProps = primaryChildProps

		if enableProfilerTimer and bit32.band(workInProgress.mode, ProfileMode) ~= 0 then
			primaryChildFragment.actualDuration = 0
			primaryChildFragment.actualStartTime = -1
			primaryChildFragment.selfBaseDuration = 0
			primaryChildFragment.treeBaseDuration = 0
		end
	else
		primaryChildFragment = createFiberFromOffscreen(primaryChildProps, mode, ReactFiberLane.NoLanes, nil)
	end
	fallbackChildFragment = createFiberFromFragment(fallbackChildren, mode, renderLanes, nil)

	primaryChildFragment.return_ = workInProgress
	fallbackChildFragment.return_ = workInProgress
	primaryChildFragment.sibling = fallbackChildFragment
	workInProgress.child = primaryChildFragment
	return fallbackChildFragment
end

local function createWorkInProgressOffscreenFiber(currentPrimaryChildFragment, p) -- 2 equivalent calls inferred from this helper
	return createWorkInProgress(currentPrimaryChildFragment, p)
end

function updateSuspensePrimaryChildren(current, workInProgress, primaryChildren, renderLanes)
	local currentPrimaryChildFragment = current.child
	local currentFallbackChildFragment = currentPrimaryChildFragment.sibling

	local primaryChildFragment = createWorkInProgressOffscreenFiber(currentPrimaryChildFragment, { -- inferred equivalent call
		mode = "visible",
		children = primaryChildren,
	})
	if bit32.band(workInProgress.mode, BlockingMode) == NoMode then
		primaryChildFragment.lanes = renderLanes
	end
	primaryChildFragment.return_ = workInProgress
	primaryChildFragment.sibling = nil
	if currentFallbackChildFragment ~= nil then
		local deletions = workInProgress.deletions
		if deletions == nil then
			workInProgress.deletions = { currentFallbackChildFragment }

			workInProgress.flags = bit32.bor(workInProgress.flags, Deletion)
		else
			table.insert(deletions, currentFallbackChildFragment)
		end
	end

	workInProgress.child = primaryChildFragment
	return primaryChildFragment
end

function updateSuspenseFallbackChildren(current, workInProgress, primaryChildren, fallbackChildren, renderLanes)
	local mode = workInProgress.mode
	local currentPrimaryChildFragment = current.child
	local currentFallbackChildFragment = currentPrimaryChildFragment.sibling

	local primaryChildProps = {
		mode = "hidden",
		children = primaryChildren,
	}

	local primaryChildFragment

	if bit32.band(mode, BlockingMode) == NoMode and workInProgress.child ~= currentPrimaryChildFragment then
		primaryChildFragment = workInProgress.child

		primaryChildFragment.childLanes = ReactFiberLane.NoLanes
		primaryChildFragment.pendingProps = primaryChildProps

		if enableProfilerTimer and bit32.band(workInProgress.mode, ProfileMode) ~= 0 then
			primaryChildFragment.actualDuration = 0
			primaryChildFragment.actualStartTime = -1
			primaryChildFragment.selfBaseDuration = currentPrimaryChildFragment.selfBaseDuration
			primaryChildFragment.treeBaseDuration = currentPrimaryChildFragment.treeBaseDuration
		end

		workInProgress.deletions = nil
	else
		primaryChildFragment = createWorkInProgressOffscreenFiber(currentPrimaryChildFragment, primaryChildProps) -- inferred equivalent call

		primaryChildFragment.subtreeFlags = bit32.band(currentPrimaryChildFragment.subtreeFlags, StaticMask)
	end
	local fallbackChildFragment

	if currentFallbackChildFragment ~= nil then
		fallbackChildFragment = createWorkInProgress(currentFallbackChildFragment, fallbackChildren)
	else
		fallbackChildFragment = createFiberFromFragment(fallbackChildren, mode, renderLanes, nil)

		fallbackChildFragment.flags = bit32.bor(fallbackChildFragment.flags, Placement)
	end

	fallbackChildFragment.return_ = workInProgress
	primaryChildFragment.return_ = workInProgress
	primaryChildFragment.sibling = fallbackChildFragment
	workInProgress.child = primaryChildFragment

	return fallbackChildFragment
end

local function retrySuspenseComponentWithoutHydrating(current, workInProgress, renderLanes) -- 4 equivalent calls inferred from this helper
	reconcileChildFibers(workInProgress, current.child, nil, renderLanes)

	local nextProps = workInProgress.pendingProps
	local primaryChildren = nextProps.children

	local primaryChildFragment = mountSuspensePrimaryChildren(workInProgress, primaryChildren, renderLanes)

	primaryChildFragment.flags = bit32.bor(primaryChildFragment.flags, Placement)
	workInProgress.memoizedState = nil

	return primaryChildFragment
end

function mountSuspenseFallbackAfterRetryWithoutHydrating(
	current,
	workInProgress,
	primaryChildren,
	fallbackChildren,
	renderLanes
)
	local mode = workInProgress.mode

	local primaryChildFragment = createFiberFromOffscreen(primaryChildren, mode, ReactFiberLane.NoLanes, nil)

	local fallbackChildFragment = createFiberFromFragment(fallbackChildren, mode, renderLanes, nil)

	fallbackChildFragment.flags = bit32.bor(fallbackChildFragment.flags, Placement)

	primaryChildFragment.return_ = workInProgress
	fallbackChildFragment.return_ = workInProgress
	primaryChildFragment.sibling = fallbackChildFragment
	workInProgress.child = primaryChildFragment

	if bit32.band(workInProgress.mode, BlockingMode) ~= NoMode then
		reconcileChildFibers(workInProgress, current.child, nil, renderLanes)
	end

	return fallbackChildFragment
end

function mountDehydratedSuspenseComponent(workInProgress, suspenseInstance, renderLanes)
	if bit32.band(workInProgress.mode, BlockingMode) == NoMode then
		if __DEV__ then
			console.error(
				"Cannot hydrate Suspense in legacy mode. Switch fromReactDOM.hydrate(element, container) to ReactDOM.createBlockingRoot(container, { hydrate: true }).render(element) or remove the Suspense componentsthe server rendered components."
			)
		end

		workInProgress.lanes = ReactFiberLane.laneToLanes(ReactFiberLane.SyncLane)
	elseif isSuspenseInstanceFallback(suspenseInstance) then
		if enableSchedulerTracing then
			markSpawnedWork(ReactFiberLane.DefaultHydrationLane)
		end
		workInProgress.lanes = ReactFiberLane.laneToLanes(ReactFiberLane.DefaultHydrationLane)
	else
		workInProgress.lanes = ReactFiberLane.laneToLanes(ReactFiberLane.OffscreenLane)
		if enableSchedulerTracing then
			markSpawnedWork(ReactFiberLane.OffscreenLane)
		end
	end
	return nil
end

function updateDehydratedSuspenseComponent(current, workInProgress, suspenseInstance, suspenseState, renderLanes)
	warnIfHydrating()

	if bit32.band(getExecutionContext(), RetryAfterError) ~= NoContext then
		return retrySuspenseComponentWithoutHydrating(current, workInProgress, renderLanes) -- inferred equivalent call
	elseif bit32.band(workInProgress.mode, BlockingMode) == NoMode then
		return retrySuspenseComponentWithoutHydrating(current, workInProgress, renderLanes) -- inferred equivalent call
	elseif isSuspenseInstanceFallback(suspenseInstance) then
		return retrySuspenseComponentWithoutHydrating(current, workInProgress, renderLanes) -- inferred equivalent call
	end

	local hasContextChanged = ReactFiberLane.includesSomeLane(renderLanes, current.childLanes)
	if didReceiveUpdate or hasContextChanged then
		local root = getWorkInProgressRoot()
		if root ~= nil then
			local attemptHydrationAtLane = ReactFiberLane.getBumpedLaneForHydration(root, renderLanes)

			if
				attemptHydrationAtLane ~= ReactFiberLane.NoLane
				and attemptHydrationAtLane ~= suspenseState.retryLane
			then
				suspenseState.retryLane = attemptHydrationAtLane

				local eventTime = ReactFiberLane.NoTimestamp
				scheduleUpdateOnFiber(current, attemptHydrationAtLane, eventTime)
			end
		end

		renderDidSuspendDelayIfPossible()
		return retrySuspenseComponentWithoutHydrating(current, workInProgress, renderLanes) -- inferred equivalent call
	end

	if isSuspenseInstancePending(suspenseInstance) then
		workInProgress.flags = bit32.bor(workInProgress.flags, DidCapture)

		workInProgress.child = current.child

		local function retry()
			return retryDehydratedSuspenseBoundary(current)
		end

		if enableSchedulerTracing then
			if Schedule_tracing_wrap == nil then
				Schedule_tracing_wrap = require(Packages.Scheduler).tracing.unstable_wrap
			end
			retry = Schedule_tracing_wrap(retry)
		end

		registerSuspenseInstanceRetry(suspenseInstance, retry)
		return nil
	end

	reenterHydrationStateFromDehydratedSuspenseInstance(
		workInProgress,
		suspenseInstance
	)
	local nextProps = workInProgress.pendingProps
	local primaryChildren = nextProps.children

	local primaryChildFragment = mountSuspensePrimaryChildren(workInProgress, primaryChildren, renderLanes)

	primaryChildFragment.flags = bit32.bor(primaryChildFragment.flags, Hydrating)
	return primaryChildFragment
end

function updatePortalComponent(current, workInProgress, renderLanes)
	pushHostContainer(workInProgress, workInProgress.stateNode.containerInfo)
	local nextChildren = workInProgress.pendingProps
	if current == nil then
		workInProgress.child = reconcileChildFibers(workInProgress, nil, nextChildren, renderLanes)
	else
		reconcileChildren(current, workInProgress, nextChildren, renderLanes)
	end
	return workInProgress.child
end

local hasWarnedAboutUsingNoValuePropOnContextProvider = false

local function updateContextProvider(current, workInProgress, renderLanes)
	local providerType = workInProgress.type
	local context = providerType._context

	local newProps = workInProgress.pendingProps
	local oldProps = workInProgress.memoizedProps

	local newValue = newProps.value

	if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		if
			Array.indexOf(Object.keys(newProps), "value") < 1
			and not hasWarnedAboutUsingNoValuePropOnContextProvider
		then
			hasWarnedAboutUsingNoValuePropOnContextProvider = true
			console.error(
				"The `value` prop is required for the `<Context.Provider>`. Did you misspell it or forget to pass it?"
			)
		end

		local providerPropTypes = workInProgress.type.propTypes
		local validateProps = workInProgress.type.validateProps

		if providerPropTypes or validateProps then
			checkPropTypes(
				providerPropTypes,
				validateProps,
				newProps,
				"prop",
				"Context.Provider"
			)
		end
	end

	pushProvider(workInProgress, newValue)

	if oldProps ~= nil then
		local oldValue = oldProps.value
		local changedBits = calculateChangedBits(context, newValue, oldValue)
		if changedBits == 0 then
			if oldProps.children == newProps.children and not hasLegacyContextChanged() then
				return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
			end
		else
			propagateContextChange(workInProgress, context, changedBits, renderLanes)
		end
	end

	local newChildren = newProps.children
	reconcileChildren(current, workInProgress, newChildren, renderLanes)
	return workInProgress.child
end

local hasWarnedAbout = {
	usingContextAsConsumer = false,
	usingLegacyConsumer = false,
}

function updateContextConsumer(current, workInProgress, renderLanes)
	local context = workInProgress.type

	if __DEV__ then
		if context._context == nil then
			if context ~= context.Consumer and not hasWarnedAbout.usingContextAsConsumer then
				hasWarnedAbout.usingContextAsConsumer = true
				console.error(
					"Rendering <Context> directly is not supported and will be removed in a future major release. Did you mean to render <Context.Consumer> instead?"
				)
			end
		else
			context = context._context
		end
	end
	local newProps = workInProgress.pendingProps

	local render

	if newProps.render then
		if __DEV__ and __COMPAT_WARNINGS__ and not hasWarnedAbout.usingLegacyConsumer then
			hasWarnedAbout.usingLegacyConsumer = true
			console.warn(
				[[
Your Context.Consumer component is using legacy Roact syntax, which won't be supported in future versions of Roact. 
Please provide no props and supply the 'render' function as a child (the 3rd argument of createElement). For example: 
       createElement(ContextConsumer, {render = function(...) end})
becomes:
       createElement(ContextConsumer, nil, function(...) end)
For more info, reference the React documentation here: 
https://reactjs.org/docs/context.html#contextconsumer]]
			)
		end

		render = newProps.render
	else
		render = newProps.children
	end

	if __DEV__ and type(render) ~= "function" then
		console.error(
			"A context consumer was rendered with multiple children, or a child that isn't a function. A context consumer expects a single child that is a function. If you did pass a function, make sure there is no trailing or leading whitespace around it."
		)
	end

	prepareToReadContext(
		workInProgress,
		renderLanes,
		exports.markWorkInProgressReceivedUpdate
	)
	local newValue = readContext(context, newProps.unstable_observedBits)
	local newChildren

	if __DEV__ then
		ReactCurrentOwner.current = workInProgress
		setIsRendering(true)
		newChildren = render(newValue)
		setIsRendering(false)
	else
		newChildren = render(newValue)
	end

	workInProgress.flags = bit32.bor(workInProgress.flags, PerformedWork)
	reconcileChildren(current, workInProgress, newChildren, renderLanes)
	return workInProgress.child
end

function exports.markWorkInProgressReceivedUpdate()
	didReceiveUpdate = true
end

function bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
	if current then
		workInProgress.dependencies = current.dependencies
	end

	if enableProfilerTimer then
		stopProfilerTimerIfRunning(workInProgress)
	end

	markSkippedUpdateLanes(workInProgress.lanes)

	if not ReactFiberLane.includesSomeLane(renderLanes, workInProgress.childLanes) then
		return nil
	end

	cloneChildFibers(current, workInProgress)
	return workInProgress.child
end

function remountFiber(current, oldWorkInProgress, newWorkInProgress)
	if __DEV__ then
		local returnFiber = oldWorkInProgress.return_
		if returnFiber == nil then
			error("Cannot swap the root fiber.")
		end

		assert(returnFiber ~= nil, "returnFiber was nil in remountFiber")

		current.alternate = nil
		oldWorkInProgress.alternate = nil

		newWorkInProgress.index = oldWorkInProgress.index
		newWorkInProgress.sibling = oldWorkInProgress.sibling
		newWorkInProgress.return_ = oldWorkInProgress.return_
		newWorkInProgress.ref = oldWorkInProgress.ref

		if oldWorkInProgress == returnFiber.child then
			returnFiber.child = newWorkInProgress
		else
			local prevSibling = returnFiber.child
			if prevSibling == nil then
				error("Expected parent to have a child.")
			end

			assert(prevSibling ~= nil, "prevSibling was nil in remountFiber")

			while prevSibling.sibling ~= oldWorkInProgress do
				prevSibling = prevSibling.sibling
				if prevSibling == nil then
					error("Expected to find the previous sibling.")
				end
			end
			prevSibling.sibling = newWorkInProgress
		end

		local deletions = returnFiber.deletions
		if deletions == nil then
			returnFiber.deletions = { current }

			returnFiber.flags = bit32.bor(returnFiber.flags, Deletion)
		else
			table.insert(deletions, current)
		end

		newWorkInProgress.flags = bit32.bor(newWorkInProgress.flags, Placement)

		return newWorkInProgress
	end
	error("Did not expect this call in production. This is a bug in React. Please file an issue.")
end

function exports.beginWork(current, workInProgress, renderLanes)
	local updateLanes = workInProgress.lanes

	if __DEV__ and workInProgress._debugNeedsRemount and current ~= nil then
		return remountFiber(
			current,
			workInProgress,
			createFiberFromTypeAndProps(
				workInProgress.type,
				workInProgress.key,
				workInProgress.pendingProps,
				workInProgress._debugOwner or nil,
				workInProgress.mode,
				workInProgress.lanes
			)
		)
	end

	if current ~= nil then
		local oldProps = current.memoizedProps
		local newProps = workInProgress.pendingProps

		if oldProps ~= newProps or hasLegacyContextChanged() or __DEV__ and workInProgress.type ~= current.type then
			didReceiveUpdate = true
		elseif not ReactFiberLane.includesSomeLane(renderLanes, updateLanes) then
			didReceiveUpdate = false

			if workInProgress.tag == HostRoot then
				pushHostRootContext(workInProgress) -- inferred equivalent call
				resetHydrationState()
			elseif workInProgress.tag == HostComponent then
				pushHostContext(workInProgress)
			elseif workInProgress.tag == ClassComponent then
				local Component = workInProgress.type
				if isLegacyContextProvider(Component) then
					pushLegacyContextProvider(workInProgress)
				end
			elseif workInProgress.tag == HostPortal then
				pushHostContainer(workInProgress, workInProgress.stateNode.containerInfo)
			elseif workInProgress.tag == ContextProvider then
				local newValue = workInProgress.memoizedProps.value
				pushProvider(workInProgress, newValue)
			elseif workInProgress.tag == Profiler then
				if enableProfilerTimer then
					local stateNode = workInProgress.stateNode
					stateNode.effectDuration = 0
					stateNode.passiveEffectDuration = 0
				end
			elseif workInProgress.tag == SuspenseComponent then
				local state = workInProgress.memoizedState
				if state ~= nil then
					if enableSuspenseServerRenderer and state.dehydrated ~= nil then
						pushSuspenseContext(
							workInProgress,
							setDefaultShallowSuspenseContext(suspenseStackCursor.current)
						)

						workInProgress.flags = bit32.bor(workInProgress.flags, DidCapture)

						return nil
					end

					local primaryChildFragment = workInProgress.child
					local primaryChildLanes = primaryChildFragment.childLanes

					if ReactFiberLane.includesSomeLane(renderLanes, primaryChildLanes) then
						return updateSuspenseComponent(
							current,
							workInProgress,
							renderLanes
						)
					end

					pushSuspenseContext(
						workInProgress,
						setDefaultShallowSuspenseContext(suspenseStackCursor.current)
					)

					local child = bailoutOnAlreadyFinishedWork(
						current,
						workInProgress,
						renderLanes
					)
					if child ~= nil then
						return child.sibling
					end

					return nil
				end

				pushSuspenseContext(
					workInProgress,
					setDefaultShallowSuspenseContext(suspenseStackCursor.current)
				)
			elseif workInProgress.tag == SuspenseListComponent then
				unimplemented("beginWork: SuspenseListComponent") -- inferred equivalent call
			elseif workInProgress.tag == OffscreenComponent or workInProgress.tag == LegacyHiddenComponent then
				workInProgress.lanes = ReactFiberLane.NoLanes
				return updateOffscreenComponent(current, workInProgress, renderLanes)
			end
			return bailoutOnAlreadyFinishedWork(current, workInProgress, renderLanes)
		elseif bit32.band(current.flags, ForceUpdateForLegacySuspense) ~= NoFlags then
			didReceiveUpdate = true
		else
			didReceiveUpdate = false
		end
	else
		didReceiveUpdate = false
	end

	workInProgress.lanes = ReactFiberLane.NoLanes

	if workInProgress.tag == ReactWorkTags.IndeterminateComponent then
		return mountIndeterminateComponent(
			current,
			workInProgress,
			workInProgress.type,
			renderLanes
		)
	elseif workInProgress.tag == LazyComponent then
		local elementType = workInProgress.elementType
		return mountLazyComponent(
			current,
			workInProgress,
			elementType,
			updateLanes,
			renderLanes
		)
	elseif workInProgress.tag == FunctionComponent then
		local Component = workInProgress.type
		local unresolvedProps = workInProgress.pendingProps

		local resolvedProps
		if workInProgress.elementType == Component then
			resolvedProps = unresolvedProps
		else
			resolvedProps = resolveDefaultProps(Component, unresolvedProps)
		end

		return updateFunctionComponent(
			current,
			workInProgress,
			Component,
			resolvedProps,
			renderLanes
		)
	elseif workInProgress.tag == ClassComponent then
		local Component = workInProgress.type
		local unresolvedProps = workInProgress.pendingProps
		local resolvedProps = workInProgress.elementType == Component and unresolvedProps
			or resolveDefaultProps(Component, unresolvedProps)
		return updateClassComponent(
			current,
			workInProgress,
			Component,
			resolvedProps,
			renderLanes
		)
	elseif workInProgress.tag == HostRoot then
		return updateHostRoot(current, workInProgress, renderLanes)
	elseif workInProgress.tag == HostComponent then
		return updateHostComponent(current, workInProgress, renderLanes)
	elseif workInProgress.tag == HostText then
		return updateHostText(current, workInProgress) -- inferred equivalent call
	elseif workInProgress.tag == SuspenseComponent then
		return updateSuspenseComponent(current, workInProgress, renderLanes)
	elseif workInProgress.tag == HostPortal then
		return updatePortalComponent(current, workInProgress, renderLanes)
	elseif workInProgress.tag == ForwardRef then
		local type = workInProgress.type
		local unresolvedProps = workInProgress.pendingProps
		local resolvedProps = unresolvedProps
		if workInProgress.elementType ~= type then
			resolvedProps = resolveDefaultProps(type, unresolvedProps)
		end
		return updateForwardRef(current, workInProgress, type, resolvedProps, renderLanes)
	elseif workInProgress.tag == Fragment then
		return updateFragment(current, workInProgress, renderLanes)
	elseif workInProgress.tag == Mode then
		return updateMode(current, workInProgress, renderLanes)
	elseif workInProgress.tag == Profiler then
		return updateProfiler(current, workInProgress, renderLanes)
	elseif workInProgress.tag == ContextProvider then
		return updateContextProvider(current, workInProgress, renderLanes)
	elseif workInProgress.tag == ContextConsumer then
		return updateContextConsumer(current, workInProgress, renderLanes)
	elseif workInProgress.tag == MemoComponent then
		local type_ = workInProgress.type
		local unresolvedProps = workInProgress.pendingProps

		local resolvedProps = resolveDefaultProps(type_, unresolvedProps)
		if
			(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
			and workInProgress.type ~= workInProgress.elementType
		then
			local outerPropTypes
			local validateProps

			if type(type_) == "table" then
				outerPropTypes = type_.propTypes
				validateProps = type_.validateProps
			end
			if outerPropTypes or validateProps then
				checkPropTypes(
					outerPropTypes,
					validateProps,
					resolvedProps,
					"prop",
					getComponentName(type_)
				)
			end
		end

		resolvedProps = resolveDefaultProps(type_.type, resolvedProps)
		return updateMemoComponent(
			current,
			workInProgress,
			type_,
			resolvedProps,
			updateLanes,
			renderLanes
		)
	elseif workInProgress.tag == SimpleMemoComponent then
		return updateSimpleMemoComponent(
			current,
			workInProgress,
			workInProgress.type,
			workInProgress.pendingProps,
			updateLanes,
			renderLanes
		)
	elseif workInProgress.tag == IncompleteClassComponent then
		local Component = workInProgress.type
		local unresolvedProps = workInProgress.pendingProps
		local resolvedProps = workInProgress.elementType == Component and unresolvedProps
			or resolveDefaultProps(Component, unresolvedProps)
		return mountIncompleteClassComponent(
			current,
			workInProgress,
			Component,
			resolvedProps,
			renderLanes
		)
	elseif workInProgress.tag == OffscreenComponent then
		return updateOffscreenComponent(current, workInProgress, renderLanes)
	elseif workInProgress.tag == LegacyHiddenComponent then
		return updateOffscreenComponent(current, workInProgress, renderLanes)
	end
	invariant(
		false,
		"Unknown unit of work tag (%s). This error is likely caused by a bug in React. Please file an issue.",
		tostring(workInProgress.tag)
	)
	return nil
end

return exports