-- 29 of 30 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local Shared = require(Package.Shared)

local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local __DEV__ = ReactGlobals.__DEV__

local console = require(Package.Shared).console

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactRootTags = require(script.Parent.ReactRootTags)

local ReactFiberFlags = require(script.Parent.ReactFiberFlags)

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactWorkTags = require(script.Parent.ReactWorkTags)
local FundamentalComponent = ReactWorkTags.FundamentalComponent
local Shared2 = require(Package.Shared)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactFiberSuspenseComponentnew = require(script.Parent["ReactFiberSuspenseComponent.new"])

local ReactFiberTreeReflection = require(script.Parent.ReactFiberTreeReflection)
local findCurrentHostFiber = ReactFiberTreeReflection.findCurrentHostFiber

local findCurrentHostFiberWithNoPortals = ReactFiberTreeReflection.findCurrentHostFiberWithNoPortals
local getInstance = require(Package.Shared).ReactInstanceMap.get
local HostComponent = ReactWorkTags.HostComponent
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local getComponentName = require(Package.Shared).getComponentName
local invariant = require(Package.Shared).invariant
local describeError = require(Package.Shared).describeError

local enableSchedulingProfiler = require(Package.Shared).ReactFeatureFlags.enableSchedulingProfiler
local ReactSharedInternals = require(Package.Shared).ReactSharedInternals
local getPublicInstance = require(script.Parent.ReactFiberHostConfig).getPublicInstance
local ReactFiberContextnew = require(script.Parent["ReactFiberContext.new"])
local findCurrentUnmaskedContext = ReactFiberContextnew.findCurrentUnmaskedContext
local processChildContext = ReactFiberContextnew.processChildContext
local emptyContextObject = ReactFiberContextnew.emptyContextObject
local isLegacyContextProvider = ReactFiberContextnew.isContextProvider
local ReactFiberRootnew = require(script.Parent["ReactFiberRoot.new"])
local createFiberRoot = ReactFiberRootnew.createFiberRoot
local ReactFiberDevToolsHooknew = require(script.Parent["ReactFiberDevToolsHook.new"])
local injectInternals = ReactFiberDevToolsHooknew.injectInternals
local onScheduleRoot = ReactFiberDevToolsHooknew.onScheduleRoot
local ReactFiberWorkLoopnew = require(script.Parent["ReactFiberWorkLoop.new"])
local requestEventTime = ReactFiberWorkLoopnew.requestEventTime
local requestUpdateLane = ReactFiberWorkLoopnew.requestUpdateLane
local scheduleUpdateOnFiber = ReactFiberWorkLoopnew.scheduleUpdateOnFiber
local flushRoot = ReactFiberWorkLoopnew.flushRoot
local batchedEventUpdates = ReactFiberWorkLoopnew.batchedEventUpdates
local batchedUpdates = ReactFiberWorkLoopnew.batchedUpdates
local unbatchedUpdates = ReactFiberWorkLoopnew.unbatchedUpdates
local flushSync = ReactFiberWorkLoopnew.flushSync
local flushControlled = ReactFiberWorkLoopnew.flushControlled
local deferredUpdates = ReactFiberWorkLoopnew.deferredUpdates
local discreteUpdates = ReactFiberWorkLoopnew.discreteUpdates
local flushDiscreteUpdates = ReactFiberWorkLoopnew.flushDiscreteUpdates
local flushPassiveEffects = ReactFiberWorkLoopnew.flushPassiveEffects
local warnIfNotScopedWithMatchingAct = ReactFiberWorkLoopnew.warnIfNotScopedWithMatchingAct
local warnIfUnmockedScheduler = ReactFiberWorkLoopnew.warnIfUnmockedScheduler
local IsThisRendererActing = ReactFiberWorkLoopnew.IsThisRendererActing
local act = ReactFiberWorkLoopnew.act
local ReactUpdateQueuenew = require(script.Parent["ReactUpdateQueue.new"])
local createUpdate = ReactUpdateQueuenew.createUpdate
local enqueueUpdate = ReactUpdateQueuenew.enqueueUpdate
local ReactCurrentFiber = require(script.Parent.ReactCurrentFiber)
local ReactCurrentFiberIsRendering = ReactCurrentFiber.isRendering

local resetCurrentDebugFiberInDEV = ReactCurrentFiber.resetCurrentFiber
local setCurrentDebugFiberInDEV = ReactCurrentFiber.setCurrentFiber
local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local StrictMode = ReactTypeOfMode.StrictMode
local SyncLane = ReactFiberLane.SyncLane
local InputDiscreteHydrationLane = ReactFiberLane.InputDiscreteHydrationLane
local SelectiveHydrationLane = ReactFiberLane.SelectiveHydrationLane
local NoTimestamp = ReactFiberLane.NoTimestamp
local getHighestPriorityPendingLanes = ReactFiberLane.getHighestPriorityPendingLanes
local higherPriorityLane = ReactFiberLane.higherPriorityLane
local getCurrentUpdateLanePriority = ReactFiberLane.getCurrentUpdateLanePriority
local setCurrentUpdateLanePriority = ReactFiberLane.setCurrentUpdateLanePriority
local ReactFiberHotReloadingnew = require(script.Parent["ReactFiberHotReloading.new"])
local scheduleRefresh = ReactFiberHotReloadingnew.scheduleRefresh
local scheduleRoot = ReactFiberHotReloadingnew.scheduleRoot
local setRefreshHandler = ReactFiberHotReloadingnew.setRefreshHandler
local findHostInstancesForRefresh = ReactFiberHotReloadingnew.findHostInstancesForRefresh
local SchedulingProfiler = require(script.Parent.SchedulingProfiler)
local markRenderScheduled = SchedulingProfiler.markRenderScheduled

local New = {}

New.ReactRootTags = ReactRootTags

New.ReactWorkTags = ReactWorkTags

New.ReactTypeOfMode = ReactTypeOfMode
New.ReactFiberFlags = ReactFiberFlags
New.getNearestMountedFiber = ReactFiberTreeReflection.getNearestMountedFiber
New.findCurrentFiberUsingSlowPath = ReactFiberTreeReflection.findCurrentFiberUsingSlowPath

New.createPortal = require(script.Parent.ReactPortal).createPortal

local didWarnAboutNestedUpdates
local didWarnAboutFindNodeInStrictMode

if __DEV__ then
	didWarnAboutNestedUpdates = false
	didWarnAboutFindNodeInStrictMode = {}
end

local function getContextForSubtree(parentComponent) -- 1 equivalent call inferred from this helper
	if not parentComponent then
		return emptyContextObject
	end

	local fiber = getInstance(parentComponent)
	local parentContext = findCurrentUnmaskedContext(fiber)

	if fiber.tag == ClassComponent then
		local Component = fiber.type
		if isLegacyContextProvider(Component) then
			return processChildContext(fiber, Component, parentContext)
		end
	end

	return parentContext
end

local function findHostInstance(component)
	local fiber = getInstance(component)
	if fiber == nil then
		if typeof(component.render) == "function" then
			invariant(false, "Unable to find node on an unmounted component.")
		else
			invariant(
				false,
				"Argument appears to not be a ReactComponent. Keys: %s",
				table.concat(Object.keys(component))
			)
		end
	end
	local hostFiber = findCurrentHostFiber(fiber)
	if hostFiber == nil then
		return nil
	end
	return hostFiber.stateNode
end

function New.createContainer(containerInfo, tag, hydrate: boolean, hydrationCallbacks)
	return createFiberRoot(containerInfo, tag, hydrate, hydrationCallbacks)
end

function New.updateContainer(element, container, parentComponent, callback)
	if __DEV__ then
		onScheduleRoot(container, element)
	end
	local current = container.current
	local eventTime = requestEventTime()
	if __DEV__ and ReactGlobals.__TESTEZ_RUNNING_TEST__ then
		warnIfUnmockedScheduler(current)
		warnIfNotScopedWithMatchingAct(current)
	end

	local lane = requestUpdateLane(current)

	if enableSchedulingProfiler then
		markRenderScheduled(lane)
	end
	local context = getContextForSubtree(parentComponent) -- inferred equivalent call
	if container.context == nil then
		container.context = context
	else
		container.pendingContext = context
	end

	if
		__DEV__
		and ReactCurrentFiberIsRendering
		and ReactCurrentFiber.current ~= nil
		and not didWarnAboutNestedUpdates
	then
		didWarnAboutNestedUpdates = true
		console.error(
			"Render methods should be a pure function of props and state; triggering nested component updates from render is not allowed. If necessary, trigger nested updates in componentDidUpdate.\n\nCheck the render method of %s.",
			getComponentName(ReactCurrentFiber.current.type) or "Unknown"
		)
	end

	local update = createUpdate(eventTime, lane)

	if element == nil then
		element = Object.None
	end

	update.payload = { element = element }

	if callback ~= nil then
		if __DEV__ and typeof(callback) ~= "function" then
			console.error(
				"render(...): Expected the last optional `callback` argument to be a function. Instead received: %s.",
				tostring(callback)
			)
		end

		update.callback = callback
	end

	enqueueUpdate(current, update)
	scheduleUpdateOnFiber(current, lane, eventTime)

	return lane
end

New.batchedEventUpdates = batchedEventUpdates
New.batchedUpdates = batchedUpdates
New.unbatchedUpdates = unbatchedUpdates
New.deferredUpdates = deferredUpdates
New.discreteUpdates = discreteUpdates
New.flushDiscreteUpdates = flushDiscreteUpdates
New.flushControlled = flushControlled
New.flushSync = flushSync
New.flushPassiveEffects = flushPassiveEffects
New.IsThisRendererActing = IsThisRendererActing
New.act = act

function New.getPublicRootInstance(container)
	local containerFiber = container.current
	if not containerFiber.child then
		return nil
	end
	if containerFiber.child.tag == HostComponent then
		return getPublicInstance(containerFiber.child.stateNode)
	end
	return containerFiber.child.stateNode
end

local markRetryLaneIfNotHydrated

function New.attemptSynchronousHydration(fiber)
	if fiber.tag == HostRoot then
		local root = fiber.stateNode
		if root.hydrate then
			local lanes = getHighestPriorityPendingLanes(root)
			flushRoot(root, lanes)
		end
	elseif fiber.tag == SuspenseComponent then
		local eventTime = requestEventTime()
		flushSync(function()
			return scheduleUpdateOnFiber(fiber, SyncLane, eventTime)
		end)

		markRetryLaneIfNotHydrated(fiber, InputDiscreteHydrationLane)
	end
end

local function markRetryLaneImpl(fiber, retryLane) -- 2 equivalent calls inferred from this helper
	local suspenseState = fiber.memoizedState
	if suspenseState and suspenseState ~= nil and suspenseState.dehydrated ~= nil then
		suspenseState.retryLane = higherPriorityLane(suspenseState.retryLane, retryLane)
	end
end

markRetryLaneIfNotHydrated = function(fiber, retryLane)
	markRetryLaneImpl(fiber, retryLane) -- inferred equivalent call

	local alternate = fiber.alternate
	if alternate then
		markRetryLaneImpl(alternate, retryLane) -- inferred equivalent call
	end
end

function New.attemptUserBlockingHydration(fiber)
	if fiber.tag ~= SuspenseComponent then
		return
	end

	local eventTime = requestEventTime()

	scheduleUpdateOnFiber(fiber, InputDiscreteHydrationLane, eventTime)
	markRetryLaneIfNotHydrated(fiber, InputDiscreteHydrationLane)
end

function New.attemptContinuousHydration(fiber)
	if fiber.tag ~= SuspenseComponent then
		return
	end

	local eventTime = requestEventTime()

	scheduleUpdateOnFiber(fiber, SelectiveHydrationLane, eventTime)
	markRetryLaneIfNotHydrated(fiber, SelectiveHydrationLane)
end

function New.attemptHydrationAtCurrentPriority(fiber)
	if fiber.tag ~= SuspenseComponent then
		return
	end

	local eventTime = requestEventTime()
	local lane = requestUpdateLane(fiber)
	scheduleUpdateOnFiber(fiber, lane, eventTime)
	markRetryLaneIfNotHydrated(fiber, lane)
end

function New.runWithPriority(priority, fn)
	local previousPriority = getCurrentUpdateLanePriority()

	setCurrentUpdateLanePriority(priority)
	local ok, result = xpcall(fn, describeError)
	setCurrentUpdateLanePriority(previousPriority)
	if not ok then
		error(result)
	end
	return result
end

New.getCurrentUpdateLanePriority = getCurrentUpdateLanePriority

New.findHostInstance = findHostInstance

function New.findHostInstanceWithWarning(component, methodName: string)
	if __DEV__ then
		local fiber = getInstance(component)
		if fiber == nil then
			if typeof(component.render) == "function" then
				invariant(false, "Unable to find node on an unmounted component.")
			else
				invariant(
					false,
					"Argument appears to not be a ReactComponent. Keys: %s",
					table.concat(Object.keys(component))
				)
			end
		end
		local hostFiber = findCurrentHostFiber(fiber)
		if hostFiber == nil then
			return nil
		end
		if bit32.band(hostFiber.mode, StrictMode) ~= 0 then
			local componentName = getComponentName(fiber.type) or "Component"
			if not didWarnAboutFindNodeInStrictMode[componentName] then
				didWarnAboutFindNodeInStrictMode[componentName] = true

				local previousFiber = ReactCurrentFiber.current
				local ok, result = xpcall(function()
					setCurrentDebugFiberInDEV(hostFiber)
					if bit32.band(fiber.mode, StrictMode) ~= 0 then
						console.error(
							"%s is deprecated in StrictMode. %s was passed an instance of %s which is inside StrictMode. Instead, add a ref directly to the element you want to reference. Learn more about using refs safely here: https://reactjs.org/link/strict-mode-find-node",
							methodName,
							methodName,
							componentName
						)
					else
						console.error(
							"%s is deprecated in StrictMode. %s was passed an instance of %s which renders StrictMode children. Instead, add a ref directly to the element you want to reference. Learn more about using refs safely here: https://reactjs.org/link/strict-mode-find-node",
							methodName,
							methodName,
							componentName
						)
					end
				end, describeError)

				if previousFiber then
					setCurrentDebugFiberInDEV(previousFiber)
				else
					resetCurrentDebugFiberInDEV()
				end

				if not ok then
					error(result)
				end
			end
		end
		return hostFiber.stateNode
	end
	return findHostInstance(component)
end

function New.findHostInstanceWithNoPortals(fiber)
	local hostFiber = findCurrentHostFiberWithNoPortals(fiber)
	if hostFiber == nil then
		return nil
	end
	if hostFiber.tag == FundamentalComponent then
		return hostFiber.stateNode.instance
	end
	return hostFiber.stateNode
end

local function shouldSuspendImpl(_): boolean
	return false
end

function New.shouldSuspend(p)
	return shouldSuspendImpl(p)
end

local overrideHookState
local overrideHookStateDeletePath
local overrideHookStateRenamePath
local overrideProps
local overridePropsDeletePath
local overridePropsRenamePath
local scheduleUpdate
local setSuspenseHandler

if __DEV__ then
	local function copyWithDeleteImpl(obj, path, index: number)
		local key = path[index]

		local updated = if Array.isArray(obj) then Array.slice(obj) else table.clone(obj)

		if index + 1 == #path then
			if Array.isArray(updated) then
				Array.splice(updated, key, 1)
			else
				updated[key] = nil
			end
			return updated
		end

		updated[key] = copyWithDeleteImpl(obj[key], path, index + 1)
		return updated
	end

	local function copyWithDelete(obj, path) -- 2 equivalent calls inferred from this helper
		return copyWithDeleteImpl(obj, path, 0)
	end

	local function copyWithRenameImpl(obj, oldPath, newPath, index: number)
		local oldKey = oldPath[index]

		local updated = if Array.isArray(obj) then Array.slice(obj) else table.clone(obj)

		if index + 1 == #oldPath then
			local newKey = newPath[index]

			updated[newKey] = updated[oldKey]
			if Array.isArray(updated) then
				Array.splice(updated, oldKey, 1)
			else
				updated[oldKey] = nil
			end
		else
			updated[oldKey] = copyWithRenameImpl(
				obj[oldKey],
				oldPath,
				newPath,
				index + 1
			)
		end
		return updated
	end

	local function copyWithRename(obj, oldPath, newPath)
		if #oldPath ~= #newPath then
			console.warn("copyWithRename() expects paths of the same length")
			return nil
		end
		for i = 1, #newPath do
			if oldPath[i] ~= newPath[i] then
				console.warn(
					"copyWithRename() expects paths to be the same except for the deepest key"
				)
				return nil
			end
		end

		return copyWithRenameImpl(obj, oldPath, newPath, 0)
	end

	local function copyWithSetImpl(obj, path, index: number, value)
		if index >= #path + 1 then
			return value
		end
		local key = path[index]

		local updated = if Array.isArray(obj) then Array.slice(obj) else table.clone(obj)

		updated[key] = copyWithSetImpl(obj[key], path, index + 2, value)
		return updated
	end

	local function copyWithSet(obj, path, value) -- 2 equivalent calls inferred from this helper
		return copyWithSetImpl(obj, path, 1, value)
	end

	local function findHook(fiber, id: number) -- 3 equivalent calls inferred from this helper
		local currentHook = fiber.memoizedState
		while currentHook ~= nil and id > 1 do
			currentHook = currentHook.next
			id -= 1
		end
		return currentHook
	end

	overrideHookState = function(fiber, id: number, path, value)
		local hook = findHook(fiber, id) -- inferred equivalent call
		if hook ~= nil then
			local newState = copyWithSet(hook.memoizedState, path, value) -- inferred equivalent call
			hook.memoizedState = newState
			hook.baseState = newState

			fiber.memoizedProps = table.clone(fiber.memoizedProps)

			scheduleUpdateOnFiber(fiber, SyncLane, NoTimestamp)
		end
	end
	overrideHookStateDeletePath = function(fiber, id: number, path)
		local hook = findHook(fiber, id) -- inferred equivalent call
		if hook ~= nil then
			local newState = copyWithDelete(hook.memoizedState, path) -- inferred equivalent call
			hook.memoizedState = newState
			hook.baseState = newState

			fiber.memoizedProps = table.clone(fiber.memoizedProps)

			scheduleUpdateOnFiber(fiber, SyncLane, NoTimestamp)
		end
	end
	overrideHookStateRenamePath = function(fiber, id: number, oldPath, newPath)
		local hook = findHook(fiber, id) -- inferred equivalent call
		if hook ~= nil then
			local newState = copyWithRename(hook.memoizedState, oldPath, newPath)
			hook.memoizedState = newState
			hook.baseState = newState

			fiber.memoizedProps = table.clone(fiber.memoizedProps)

			scheduleUpdateOnFiber(fiber, SyncLane, NoTimestamp)
		end
	end

	overrideProps = function(fiber, path, value)
		fiber.pendingProps = copyWithSet(fiber.memoizedProps, path, value) -- inferred equivalent call

		local alternate = fiber.alternate
		if alternate then
			alternate.pendingProps = fiber.pendingProps
		end
		scheduleUpdateOnFiber(fiber, SyncLane, NoTimestamp)
	end
	overridePropsDeletePath = function(fiber, path)
		fiber.pendingProps = copyWithDelete(fiber.memoizedProps, path) -- inferred equivalent call

		local alternate = fiber.alternate
		if alternate then
			alternate.pendingProps = fiber.pendingProps
		end
		scheduleUpdateOnFiber(fiber, SyncLane, NoTimestamp)
	end
	overridePropsRenamePath = function(fiber, oldPath, newPath)
		fiber.pendingProps = copyWithRename(fiber.memoizedProps, oldPath, newPath)

		local alternate = fiber.alternate
		if alternate then
			alternate.pendingProps = fiber.pendingProps
		end
		scheduleUpdateOnFiber(fiber, SyncLane, NoTimestamp)
	end

	scheduleUpdate = function(p)
		scheduleUpdateOnFiber(p, SyncLane, NoTimestamp)
	end

	setSuspenseHandler = function(callback)
		shouldSuspendImpl = callback
	end
end

function findHostInstanceByFiber(fiber)
	local hostFiber = findCurrentHostFiber(fiber)
	if hostFiber == nil then
		return nil
	end
	return hostFiber.stateNode
end

function emptyFindFiberByHostInstance(_)
	return nil
end

function getCurrentFiberForDevTools()
	return ReactCurrentFiber.current
end

function New.injectIntoDevTools(devToolsConfig)
	local findFiberByHostInstance = devToolsConfig.findFiberByHostInstance
	local ReactCurrentDispatcher = ReactSharedInternals.ReactCurrentDispatcher
	local getCurrentFiber
	if __DEV__ then
		getCurrentFiber = getCurrentFiberForDevTools
	end
	return injectInternals({
		bundleType = devToolsConfig.bundleType,
		version = devToolsConfig.version,
		rendererPackageName = devToolsConfig.rendererPackageName,
		rendererConfig = devToolsConfig.rendererConfig,
		overrideHookState = overrideHookState,
		overrideHookStateDeletePath = overrideHookStateDeletePath,
		overrideHookStateRenamePath = overrideHookStateRenamePath,
		overrideProps = overrideProps,
		overridePropsDeletePath = overridePropsDeletePath,
		overridePropsRenamePath = overridePropsRenamePath,
		setSuspenseHandler = setSuspenseHandler,
		scheduleUpdate = scheduleUpdate,
		currentDispatcherRef = ReactCurrentDispatcher,
		findHostInstanceByFiber = findHostInstanceByFiber,
		findFiberByHostInstance = findFiberByHostInstance or emptyFindFiberByHostInstance,

		findHostInstancesForRefresh = if __DEV__ then findHostInstancesForRefresh else nil,

		scheduleRefresh = if __DEV__ then scheduleRefresh else nil,
		scheduleRoot = if __DEV__ then scheduleRoot else nil,
		setRefreshHandler = if __DEV__ then setRefreshHandler else nil,

		getCurrentFiber = getCurrentFiber,
	})
end

New.robloxReactProfiling = require(script.Parent.RobloxReactProfiling)
New.schedulingProfiler = {
	profilerEventTypes = SchedulingProfiler.profilerEventTypes,
	registerProfilerEventCallback = SchedulingProfiler.registerProfilerEventCallback,
}

return New