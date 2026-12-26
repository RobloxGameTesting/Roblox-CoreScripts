-- 16 of 17 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object

local __DEV__ = ReactGlobals.__DEV__

local console = require(Package.Shared).console
local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactUpdateQueuenew = require(script.Parent["ReactUpdateQueue.new"])

local Shared = require(Package.Shared)

local React = require(Package.React)

local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local Update = ReactFiberFlags.Update
local Snapshot = ReactFiberFlags.Snapshot
local MountLayoutDev = ReactFiberFlags.MountLayoutDev

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local debugRenderPhaseSideEffectsForStrictMode = ReactFeatureFlags.debugRenderPhaseSideEffectsForStrictMode
local disableLegacyContext = ReactFeatureFlags.disableLegacyContext
local enableDebugTracing = ReactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = ReactFeatureFlags.enableSchedulingProfiler
local warnAboutDeprecatedLifecycles = ReactFeatureFlags.warnAboutDeprecatedLifecycles
local enableDoubleInvokingEffects = ReactFeatureFlags.enableDoubleInvokingEffects
local enableAllocationTrims = ReactFeatureFlags.enableAllocationTrims

local ReactStrictModeWarnings = require(script.Parent["ReactStrictModeWarnings.new"])
local isMounted = require(script.Parent.ReactFiberTreeReflection).isMounted
local ReactInstanceMap = require(Package.Shared).ReactInstanceMap
local getInstance = ReactInstanceMap.get
local setInstance = ReactInstanceMap.set
local shallowEqual = require(Package.Shared).shallowEqual
local getComponentName = require(Package.Shared).getComponentName
local UninitializedState = require(Package.Shared).UninitializedState
local describeError = require(Package.Shared).describeError

local ReactSymbols = require(Package.Shared).ReactSymbols
local REACT_CONTEXT_TYPE = ReactSymbols.REACT_CONTEXT_TYPE
local REACT_PROVIDER_TYPE = ReactSymbols.REACT_PROVIDER_TYPE

local resolveDefaultProps = require(script.Parent["ReactFiberLazyComponent.new"]).resolveDefaultProps
local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local DebugTracingMode = ReactTypeOfMode.DebugTracingMode
local StrictMode = ReactTypeOfMode.StrictMode

local enqueueUpdate = ReactUpdateQueuenew.enqueueUpdate
local processUpdateQueue = ReactUpdateQueuenew.processUpdateQueue

local checkHasForceUpdateAfterProcessing = ReactUpdateQueuenew.checkHasForceUpdateAfterProcessing

local resetHasForceUpdateBeforeProcessing = ReactUpdateQueuenew.resetHasForceUpdateBeforeProcessing
local createUpdate = ReactUpdateQueuenew.createUpdate
local ReplaceState = ReactUpdateQueuenew.ReplaceState
local ForceUpdate = ReactUpdateQueuenew.ForceUpdate
local initializeUpdateQueue = ReactUpdateQueuenew.initializeUpdateQueue
local cloneUpdateQueue = ReactUpdateQueuenew.cloneUpdateQueue
local NoLanes = ReactFiberLane.NoLanes

local ReactFiberContextnew = require(script.Parent["ReactFiberContext.new"])
local cacheContext = ReactFiberContextnew.cacheContext
local getMaskedContext = ReactFiberContextnew.getMaskedContext
local getUnmaskedContext = ReactFiberContextnew.getUnmaskedContext
local hasContextChanged = ReactFiberContextnew.hasContextChanged
local emptyContextObject = ReactFiberContextnew.emptyContextObject

local ReactFiberNewContextnew = require(script.Parent["ReactFiberNewContext.new"])
local readContext = ReactFiberNewContextnew.readContext

local DebugTracing = require(script.Parent.DebugTracing)
local logForceUpdateScheduled = DebugTracing.logForceUpdateScheduled
local logStateUpdateScheduled = DebugTracing.logStateUpdateScheduled

local ConsolePatchingDev = require(Package.Shared).ConsolePatchingDev
local disableLogs = ConsolePatchingDev.disableLogs
local reenableLogs = ConsolePatchingDev.reenableLogs

local SchedulingProfiler = require(script.Parent.SchedulingProfiler)
local markForceUpdateScheduled = SchedulingProfiler.markForceUpdateScheduled
local markStateUpdateScheduled = SchedulingProfiler.markStateUpdateScheduled

local fakeInternalInstance = {}

local emptyRefsObject = React.Component:extend("").__refs

local didWarnAboutStateAssignmentForComponent
local didWarnAboutUninitializedState
local didWarnAboutGetSnapshotBeforeUpdateWithoutDidUpdate
local didWarnAboutLegacyLifecyclesAndDerivedState

local warnOnUndefinedDerivedState
local warnOnInvalidCallback
local didWarnAboutDirectlyAssigningPropsToState
local didWarnAboutContextTypeAndContextTypes
local didWarnAboutInvalidateContextType

if __DEV__ then
	didWarnAboutStateAssignmentForComponent = {}
	didWarnAboutUninitializedState = {}
	didWarnAboutGetSnapshotBeforeUpdateWithoutDidUpdate = {}
	didWarnAboutLegacyLifecyclesAndDerivedState = {}
	didWarnAboutDirectlyAssigningPropsToState = {}

	didWarnAboutContextTypeAndContextTypes = {}
	didWarnAboutInvalidateContextType = {}

	local didWarnOnInvalidCallback = {}

	function warnOnInvalidCallback(callback, callerName: string)
		if callback == nil or type(callback) == "function" then
			return
		end
		local key = callerName .. "_" .. tostring(callback)
		if not didWarnOnInvalidCallback[key] then
			didWarnOnInvalidCallback[key] = true
			console.error(
				"%s(...): Expected the last optional `callback` argument to be a function. Instead received: %s.",
				callerName,
				tostring(callback)
			)
		end
	end

	function warnOnUndefinedDerivedState(_, _) end
end

local function applyDerivedStateFromProps(workInProgress, ctor, getDerivedStateFromProps, nextProps)
	local prevState = workInProgress.memoizedState

	if __DEV__ and debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
		disableLogs()

		local ok, result = xpcall(getDerivedStateFromProps, describeError, nextProps, prevState)

		reenableLogs()

		if not ok then
			error(result)
		end
	end

	local partialState = getDerivedStateFromProps(nextProps, prevState)

	if __DEV__ then
		warnOnUndefinedDerivedState(ctor, partialState)
	end

	local memoizedState
	if enableAllocationTrims then
		memoizedState = if partialState == nil then prevState
			elseif type(prevState) == "table" and getmetatable(prevState) == nil
			then Object.assign(table.clone(prevState), partialState)
			else Object.assign({}, prevState, partialState)
	elseif partialState == nil then
		memoizedState = prevState
	else
		memoizedState = Object.assign({}, prevState, partialState)
	end

	workInProgress.memoizedState = memoizedState

	if workInProgress.lanes == NoLanes then
		local updateQueue = workInProgress.updateQueue
		updateQueue.baseState = memoizedState
	end
end

local classComponentUpdater
local function initializeClassComponentUpdater()
	local ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
	local requestEventTime = ReactFiberWorkLoop.requestEventTime
	local requestUpdateLane = ReactFiberWorkLoop.requestUpdateLane
	local scheduleUpdateOnFiber = ReactFiberWorkLoop.scheduleUpdateOnFiber

	classComponentUpdater = {
		isMounted = isMounted,
		enqueueSetState = function(inst, payload, callback)
			local fiber = getInstance(inst)
			local eventTime = requestEventTime()
			local lane = requestUpdateLane(fiber)

			local update = createUpdate(eventTime, lane, payload, callback)

			if callback ~= nil and __DEV__ then
				warnOnInvalidCallback(callback, "setState")
			end

			enqueueUpdate(fiber, update)
			scheduleUpdateOnFiber(fiber, lane, eventTime)

			if __DEV__ and enableDebugTracing and bit32.band(fiber.mode, DebugTracingMode) ~= 0 then
				logStateUpdateScheduled(getComponentName(fiber.type) or "Unknown", lane, payload)
			end

			if enableSchedulingProfiler then
				markStateUpdateScheduled(fiber, lane)
			end
		end,
		enqueueReplaceState = function(inst, payload, callback)
			local fiber = getInstance(inst)
			local eventTime = requestEventTime()
			local lane = requestUpdateLane(fiber)

			local update = createUpdate(eventTime, lane, payload, callback)
			update.tag = ReplaceState

			if callback ~= nil and __DEV__ then
				warnOnInvalidCallback(callback, "replaceState")
			end

			enqueueUpdate(fiber, update)
			scheduleUpdateOnFiber(fiber, lane, eventTime)

			if __DEV__ and enableDebugTracing and bit32.band(fiber.mode, DebugTracingMode) ~= 0 then
				logStateUpdateScheduled(getComponentName(fiber.type) or "Unknown", lane, payload)
			end

			if enableSchedulingProfiler then
				markStateUpdateScheduled(fiber, lane)
			end
		end,
		enqueueForceUpdate = function(inst, callback)
			local fiber = getInstance(inst)
			local eventTime = requestEventTime()
			local lane = requestUpdateLane(fiber)

			local update = createUpdate(eventTime, lane, nil, callback)
			update.tag = ForceUpdate

			if callback ~= nil and __DEV__ then
				warnOnInvalidCallback(callback, "forceUpdate")
			end

			enqueueUpdate(fiber, update)
			scheduleUpdateOnFiber(fiber, lane, eventTime)

			if __DEV__ and enableDebugTracing and bit32.band(fiber.mode, DebugTracingMode) ~= 0 then
				logForceUpdateScheduled(getComponentName(fiber.type) or "Unknown", lane)
			end

			if enableSchedulingProfiler then
				markForceUpdateScheduled(fiber, lane)
			end
		end,
	}
end

local function getClassComponentUpdater() -- 3 equivalent calls inferred from this helper
	if classComponentUpdater == nil then
		initializeClassComponentUpdater()
	end
	return classComponentUpdater
end

function checkShouldComponentUpdate(workInProgress, ctor, oldProps, newProps, oldState, newState, nextContext)
	local instance = workInProgress.stateNode

	if instance.shouldComponentUpdate ~= nil and type(instance.shouldComponentUpdate) == "function" then
		if
			__DEV__
			and debugRenderPhaseSideEffectsForStrictMode
			and bit32.band(workInProgress.mode, StrictMode) ~= 0
		then
			disableLogs()

			local ok, result = xpcall(
				instance.shouldComponentUpdate,
				describeError,
				instance,
				newProps,
				newState,
				nextContext
			)

			reenableLogs()
			if not ok then
				error(result)
			end
		end

		local shouldUpdate = instance:shouldComponentUpdate(newProps, newState, nextContext)

		if __DEV__ and shouldUpdate == nil then
			console.error(
				"%s.shouldComponentUpdate(): Returned nil instead of a boolean value. Make sure to return true or false.",
				getComponentName(ctor) or "Component"
			)
		end

		return shouldUpdate
	end

	if type(ctor) == "table" and ctor.isPureReactComponent then
		return not shallowEqual(oldProps, newProps) or not shallowEqual(oldState, newState)
	end

	return true
end

local function checkClassInstance(workInProgress, ctor, newProps)
	local instance = workInProgress.stateNode
	if __DEV__ then
		local name = getComponentName(ctor) or "Component"
		local renderPresent = instance.render

		if not renderPresent then
			if type(ctor.render) == "function" then
				console.error(
					"%s(...): No `render` method found on the returned component instance: did you accidentally return an object from the constructor?",
					name
				)
			else
				console.error(
					"%s(...): No `render` method found on the returned component instance: you may have forgotten to define `render`.",
					name
				)
			end
		end

		if instance.getInitialState and not instance.getInitialState.isReactClassApproved and not instance.state then
			console.error(
				"getInitialState was defined on %s, a plain JavaScript class. This is only supported for classes created using React.createClass. Did you mean to define a state property instead?",
				name
			)
		end

		if instance.getDefaultProps and not instance.getDefaultProps.isReactClassApproved then
			console.error(
				"getDefaultProps was defined on %s, a plain JavaScript class. This is only supported for classes created using React.createClass. Use a static property to define defaultProps instead.",
				name
			)
		end

		if instance.propTypes and not ctor.propTypes then
			console.error(
				"propTypes was defined as an instance property on %s. Use a static property to define propTypes instead.",
				name
			)
		end

		if instance.contextType and not ctor.contextType then
			console.error(
				"contextType was defined as an instance property on %s. Use a static property to define contextType instead.",
				name
			)
		end

		if disableLegacyContext then
			if ctor.childContextTypes then
				console.error(
					"%s uses the legacy childContextTypes API which is no longer supported. Use React.createContext() instead.",
					name
				)
			end
			if ctor.contextTypes then
				console.error(
					"%s uses the legacy contextTypes API which is no longer supported. Use React.createContext() with static contextType instead.",
					name
				)
			end
		else
			if instance.contextTypes and not ctor.contextTypes then
				console.error(
					"contextTypes was defined as an instance property on %s. Use a static property to define contextTypes instead.",
					name
				)
			end

			if
				type(ctor) == "table"
				and ctor.contextType
				and ctor.contextTypes
				and not didWarnAboutContextTypeAndContextTypes[ctor]
			then
				didWarnAboutContextTypeAndContextTypes[ctor] = true
				console.error(
					"%s declares both contextTypes and contextType static properties. The legacy contextTypes property will be ignored.",
					name
				)
			end
		end

		if type(instance.componentShouldUpdate) == "function" then
			console.error(
				"%s has a method called componentShouldUpdate(). Did you mean shouldComponentUpdate()? The name is phrased as a question because the function is expected to return a value.",
				name
			)
		end

		if type(ctor) == "table" and ctor.isPureReactComponent and instance.shouldComponentUpdate ~= nil then
			console.error(
				"%s has a method called shouldComponentUpdate(). shouldComponentUpdate should not be used when extending React.PureComponent. Please extend React.Component if shouldComponentUpdate is used.",
				getComponentName(ctor) or "A pure component"
			)
		end
		if type(instance.componentDidUnmount) == "function" then
			console.error(
				"%s has a method called componentDidUnmount(). But there is no such lifecycle method. Did you mean componentWillUnmount()?",
				name
			)
		end
		if type(instance.componentDidReceiveProps) == "function" then
			console.error(
				"%s has a method called componentDidReceiveProps(). But there is no such lifecycle method. If you meant to update the state in response to changing props, use componentWillReceiveProps(). If you meant to fetch data or run side-effects or mutations after React has updated the UI, use componentDidUpdate().",
				name
			)
		end
		if type(instance.componentWillRecieveProps) == "function" then
			console.error(
				"%s has a method called componentWillRecieveProps(). Did you mean componentWillReceiveProps()?",
				name
			)
		end
		if type(instance.UNSAFE_componentWillRecieveProps) == "function" then
			console.error(
				"%s has a method called UNSAFE_componentWillRecieveProps(). Did you mean UNSAFE_componentWillReceiveProps()?",
				name
			)
		end
		local hasMutatedProps = instance.props ~= newProps
		if instance.props ~= nil and hasMutatedProps then
			console.error(
				"%s(...): When calling super() in `%s`, make sure to pass up the same props that your component's constructor was passed.",
				name,
				name
			)
		end
		if rawget(instance, "defaultProps") then
			console.error(
				"Setting defaultProps as an instance property on %s is not supported and will be ignored. Instead, define defaultProps as a static property on %s.",
				name,
				name
			)
		end

		if
			type(instance.getSnapshotBeforeUpdate) == "function"
			and type(instance.componentDidUpdate) ~= "function"
			and not didWarnAboutGetSnapshotBeforeUpdateWithoutDidUpdate[ctor]
		then
			didWarnAboutGetSnapshotBeforeUpdateWithoutDidUpdate[ctor] = true
			console.error(
				"%s: getSnapshotBeforeUpdate() should be used with componentDidUpdate(). This component defines getSnapshotBeforeUpdate() only.",
				getComponentName(ctor)
			)
		end

		local state = instance.state

		if state ~= nil and type(state) ~= "table" then
			console.error("%s.state: must be set to an object or nil", name)
		end

		if
			type(ctor) == "table"
			and type(instance.getChildContext) == "function"
			and type(ctor.childContextTypes) ~= "table"
		then
			console.error(
				"%s.getChildContext(): childContextTypes must be defined in order to use getChildContext().",
				name
			)
		end
	end
end

local function adoptClassInstance(workInProgress, instance) -- 1 equivalent call inferred from this helper
	instance.__updater = getClassComponentUpdater() -- inferred equivalent call
	workInProgress.stateNode = instance

	setInstance(instance, workInProgress)
	if __DEV__ then
		instance._reactInternalInstance = fakeInternalInstance
	end
end

local function constructClassInstance(workInProgress, ctor, props)
	local isLegacyContextConsumer = false
	local unmaskedContext = emptyContextObject
	local context = emptyContextObject
	local contextType = ctor.contextType

	if
		__DEV__
		and ctor.contextType ~= nil
		and contextType ~= nil
		and (contextType["$$typeof"] ~= REACT_CONTEXT_TYPE or contextType._context ~= nil)
		and not didWarnAboutInvalidateContextType[ctor]
	then
		didWarnAboutInvalidateContextType[ctor] = true

		local addendum = ""
		local addendum2

		if contextType == nil then
			addendum2 = " However, it is set to nil. This can be caused by a typo or by mixing up named and default imports. This can also happen due to a circular dependency, so try moving the createContext() call to a separate file."
		elseif type(contextType) ~= "table" then
			addendum2 = " However, it is set to a " .. type(contextType) .. "."
		elseif contextType["$$typeof"] == REACT_PROVIDER_TYPE then
			addendum2 = " Did you accidentally pass the Context.Provider instead?"
		elseif contextType._context ~= nil then
			addendum2 = " Did you accidentally pass the Context.Consumer instead?"
		else
			addendum2 = addendum .. " However, it is set to an object with keys {"
			for key, _ in contextType do
				addendum2 ..= key .. ", "
			end
			addendum2 ..= "}."
		end
		console.error(
			"%s defines an invalid contextType. contextType should point to the Context object returned by React.createContext().%s",
			getComponentName(ctor) or "Component",
			addendum2
		)
	end

	if contextType ~= nil and type(contextType) == "table" then
		context = readContext(contextType)
	elseif not disableLegacyContext then
		unmaskedContext = getUnmaskedContext(workInProgress, ctor, true)
		local contextTypes = ctor.contextTypes
		isLegacyContextConsumer = contextTypes ~= nil

		context = isLegacyContextConsumer and getMaskedContext(workInProgress, unmaskedContext) or emptyContextObject
	end

	if __DEV__ and debugRenderPhaseSideEffectsForStrictMode and bit32.band(workInProgress.mode, StrictMode) ~= 0 then
		disableLogs()

		local ok, result = xpcall(ctor.__ctor, describeError, props, context)

		reenableLogs()

		if not ok then
			error(result)
		end
	end

	local instance = ctor.__ctor(props, context)

	workInProgress.memoizedState = instance.state
	local state = workInProgress.memoizedState
	adoptClassInstance(workInProgress, instance) -- inferred equivalent call

	if __DEV__ then
		if type(ctor.getDerivedStateFromProps) == "function" and state == UninitializedState then
			local componentName = getComponentName(ctor) or "Component"
			if not didWarnAboutUninitializedState[componentName] then
				didWarnAboutUninitializedState[componentName] = true

				console.error(
					"`%s` uses `getDerivedStateFromProps` but its initial state has not been initialized. This is not recommended. Instead, define the initial state by passing an object to `self:setState` in the `init` method of `%s`. This ensures that `getDerivedStateFromProps` arguments have a consistent shape.",
					componentName,
					componentName
				)
			end
		end

		if
			type(ctor.getDerivedStateFromProps) == "function"
			or type(instance.getSnapshotBeforeUpdate) == "function"
		then
			local foundWillMountName
			local foundWillReceivePropsName
			local foundWillUpdateName

			if type(instance.componentWillMount) == "function" then
				foundWillMountName = "componentWillMount"
			elseif type(instance.UNSAFE_componentWillMount) == "function" then
				foundWillMountName = "UNSAFE_componentWillMount"
			end

			if type(instance.componentWillReceiveProps) == "function" then
				foundWillReceivePropsName = "componentWillReceiveProps"
			elseif type(instance.UNSAFE_componentWillReceiveProps) == "function" then
				foundWillReceivePropsName = "UNSAFE_componentWillReceiveProps"
			end

			if type(instance.componentWillUpdate) == "function" then
				foundWillUpdateName = "componentWillUpdate"
			elseif type(instance.UNSAFE_componentWillUpdate) == "function" then
				foundWillUpdateName = "UNSAFE_componentWillUpdate"
			end
			if foundWillMountName ~= nil or foundWillReceivePropsName ~= nil or foundWillUpdateName ~= nil then
				local componentName = getComponentName(ctor) or "Component"

				local newApiName = type(ctor.getDerivedStateFromProps) == "function" and "getDerivedStateFromProps()"
					or "getSnapshotBeforeUpdate()"

				local willMountName
				if foundWillMountName ~= nil then
					willMountName = "\n  " .. tostring(foundWillMountName)
				else
					willMountName = ""
				end

				local willReceievePropsName
				if foundWillReceivePropsName ~= nil then
					willReceievePropsName = "\n  " .. tostring(foundWillReceivePropsName)
				else
					willReceievePropsName = ""
				end

				local willUpdateName
				if foundWillUpdateName ~= nil then
					willUpdateName = "\n  " .. tostring(foundWillUpdateName)
				else
					willUpdateName = ""
				end

				if not didWarnAboutLegacyLifecyclesAndDerivedState[componentName] then
					didWarnAboutLegacyLifecyclesAndDerivedState[componentName] = true
					console.error(
						"Unsafe legacy lifecycles will not be called for components using new component APIs.\n\n%s uses %s but also contains the following legacy lifecycles:%s%s%s\n\nThe above lifecycles should be removed. Learn more about this warning here:\nhttps://reactjs.org/link/unsafe-component-lifecycles",
						componentName,
						newApiName,
						willMountName,
						willReceievePropsName,
						willUpdateName
					)
				end
			end
		end
	end

	if isLegacyContextConsumer then
		cacheContext(workInProgress, unmaskedContext, context)
	end

	return instance
end

local function callComponentWillMount(workInProgress, instance)
	local oldState = instance.state

	if instance.componentWillMount ~= nil and type(instance.componentWillMount) == "function" then
		instance:componentWillMount()
	end

	if instance.UNSAFE_componentWillMount ~= nil and type(instance.UNSAFE_componentWillMount) == "function" then
		instance:UNSAFE_componentWillMount()
	end

	if oldState ~= instance.state then
		if __DEV__ then
			console.error(
				"%s.componentWillMount(): Assigning directly to this.state is deprecated (except inside a component's constructor). Use setState instead.",
				getComponentName(workInProgress.type) or "Component"
			)
		end
		getClassComponentUpdater().enqueueReplaceState(instance, instance.state) -- inferred equivalent call
	end
end

function callComponentWillReceiveProps(workInProgress, instance, newProps, nextContext)
	local oldState = instance.state

	if instance.componentWillReceiveProps ~= nil and type(instance.componentWillReceiveProps) == "function" then
		instance:componentWillReceiveProps(newProps, nextContext)
	end

	if
		instance.UNSAFE_componentWillReceiveProps ~= nil
		and type(instance.UNSAFE_componentWillReceiveProps) == "function"
	then
		instance:UNSAFE_componentWillReceiveProps(newProps, nextContext)
	end

	if instance.state ~= oldState then
		if __DEV__ then
			local componentName = getComponentName(workInProgress.type) or "Component"
			if not didWarnAboutStateAssignmentForComponent[componentName] then
				didWarnAboutStateAssignmentForComponent[componentName] = true
				console.error(
					"%s.componentWillReceiveProps(): Assigning directly to this.state is deprecated (except inside a component's constructor). Use setState instead.",
					componentName
				)
			end
		end
		getClassComponentUpdater().enqueueReplaceState(instance, instance.state) -- inferred equivalent call
	end
end

local function mountClassInstance(workInProgress, ctor, newProps, renderLanes)
	if __DEV__ then
		checkClassInstance(workInProgress, ctor, newProps)
	end

	local instance = workInProgress.stateNode
	instance.props = newProps
	instance.state = workInProgress.memoizedState

	instance.__refs = emptyRefsObject

	initializeUpdateQueue(workInProgress)

	local contextType
	if type(ctor) == "table" then
		contextType = ctor.contextType
	end

	if contextType ~= nil and type(contextType) == "table" then
		instance.context = readContext(contextType)
	elseif disableLegacyContext then
		instance.context = emptyContextObject
	else
		local unmaskedContext = getUnmaskedContext(workInProgress, ctor, true)
		instance.context = getMaskedContext(workInProgress, unmaskedContext)
	end

	if __DEV__ then
		if instance.state == newProps then
			local componentName = getComponentName(ctor) or "Component"
			if not didWarnAboutDirectlyAssigningPropsToState[componentName] then
				didWarnAboutDirectlyAssigningPropsToState[componentName] = true
				console.error(
					"%s: It is not recommended to assign props directly to state because updates to props won't be reflected in state. In most cases, it is better to use props directly.",
					componentName
				)
			end
		end

		if bit32.band(workInProgress.mode, StrictMode) ~= 0 then
			ReactStrictModeWarnings.recordLegacyContextWarning(workInProgress, instance)
		end

		if warnAboutDeprecatedLifecycles then
			ReactStrictModeWarnings.recordUnsafeLifecycleWarnings(
				workInProgress,
				instance
			)
		end
	end

	processUpdateQueue(workInProgress, newProps, instance, renderLanes)
	instance.state = workInProgress.memoizedState

	local typeofCtor = type(ctor)
	local getDerivedStateFromProps
	if type(ctor) == "table" then
		getDerivedStateFromProps = ctor.getDerivedStateFromProps
	end
	if getDerivedStateFromProps ~= nil and type(getDerivedStateFromProps) == "function" then
		applyDerivedStateFromProps(
			workInProgress,
			ctor,
			getDerivedStateFromProps,
			newProps
		)
		instance.state = workInProgress.memoizedState
	end

	if
		typeofCtor == "table"
		and type(ctor.getDerivedStateFromProps) ~= "function"
		and type(instance.getSnapshotBeforeUpdate) ~= "function"
		and (
			type(instance.UNSAFE_componentWillMount) == "function"
			or type(instance.componentWillMount) == "function"
		)
	then
		callComponentWillMount(workInProgress, instance)

		processUpdateQueue(workInProgress, newProps, instance, renderLanes)
		instance.state = workInProgress.memoizedState
	end

	if type(instance.componentDidMount) == "function" then
		if __DEV__ and enableDoubleInvokingEffects then
			workInProgress.flags = bit32.bor(workInProgress.flags, bit32.bor(MountLayoutDev, Update))
		else
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end
	end
end

function resumeMountClassInstance(workInProgress, ctor, newProps, renderLanes)
	local instance = workInProgress.stateNode

	local oldProps = workInProgress.memoizedProps
	instance.props = oldProps

	local oldContext = instance.context
	local contextType = ctor.contextType
	local nextContext = emptyContextObject

	if contextType ~= nil and type(contextType) == "table" then
		nextContext = readContext(contextType)
	elseif not disableLegacyContext then
		local nextLegacyUnmaskedContext = getUnmaskedContext(workInProgress, ctor, true)
		nextContext = getMaskedContext(workInProgress, nextLegacyUnmaskedContext)
	end

	local getDerivedStateFromProps = ctor.getDerivedStateFromProps
	local hasNewLifecycles = type(getDerivedStateFromProps) == "function"
		or type(instance.getSnapshotBeforeUpdate) == "function"

	if
		not hasNewLifecycles
		and (
			type(instance.UNSAFE_componentWillReceiveProps) == "function"
			or type(instance.componentWillReceiveProps) == "function"
		)
		and (oldProps ~= newProps or oldContext ~= nextContext)
	then
		callComponentWillReceiveProps(workInProgress, instance, newProps, nextContext)
	end

	resetHasForceUpdateBeforeProcessing()

	local oldState = workInProgress.memoizedState
	instance.state = oldState

	processUpdateQueue(workInProgress, newProps, instance, renderLanes)
	local newState = workInProgress.memoizedState
	if
		oldProps == newProps
		and oldState == newState
		and not hasContextChanged()
		and not checkHasForceUpdateAfterProcessing()
	then
		if type(instance.componentDidMount) == "function" then
			if __DEV__ and enableDoubleInvokingEffects then
				workInProgress.flags = bit32.bor(workInProgress.flags, MountLayoutDev, Update)
			else
				workInProgress.flags = bit32.bor(workInProgress.flags, Update)
			end
		end
		return false
	end

	if getDerivedStateFromProps ~= nil and type(getDerivedStateFromProps) == "function" then
		applyDerivedStateFromProps(
			workInProgress,
			ctor,
			getDerivedStateFromProps,
			newProps
		)
		newState = workInProgress.memoizedState
	end

	local shouldUpdate = checkHasForceUpdateAfterProcessing() or checkShouldComponentUpdate(
		workInProgress,
		ctor,
		oldProps,
		newProps,
		oldState,
		newState,
		nextContext
	)

	if shouldUpdate then
		if
			not hasNewLifecycles
			and (
				type(instance.UNSAFE_componentWillMount) == "function"
				or type(instance.componentWillMount) == "function"
			)
		then
			if type(instance.componentWillMount) == "function" then
				instance:componentWillMount()
			end
			if type(instance.UNSAFE_componentWillMount) == "function" then
				instance:UNSAFE_componentWillMount()
			end
		end
		if type(instance.componentDidMount) == "function" then
			if __DEV__ and enableDoubleInvokingEffects then
				workInProgress.flags = bit32.bor(workInProgress.flags, MountLayoutDev, Update)
			else
				workInProgress.flags = bit32.bor(workInProgress.flags, Update)
			end
		end
	else
		if type(instance.componentDidMount) == "function" then
			if __DEV__ and enableDoubleInvokingEffects then
				workInProgress.flags = bit32.bor(workInProgress.flags, MountLayoutDev, Update)
			else
				workInProgress.flags = bit32.bor(workInProgress.flags, Update)
			end
		end

		workInProgress.memoizedProps = newProps
		workInProgress.memoizedState = newState
	end

	instance.props = newProps
	instance.state = newState
	instance.context = nextContext

	return shouldUpdate
end

local function updateClassInstance(current, workInProgress, ctor, newProps, renderLanes)
	local instance = workInProgress.stateNode

	cloneUpdateQueue(current, workInProgress)

	local unresolvedOldProps = workInProgress.memoizedProps
	local oldProps
	if workInProgress.type == workInProgress.elementType then
		oldProps = unresolvedOldProps
	else
		oldProps = resolveDefaultProps(workInProgress.type, unresolvedOldProps)
	end
	instance.props = oldProps
	local unresolvedNewProps = workInProgress.pendingProps

	local oldContext = instance.context
	local contextType
	local getDerivedStateFromProps

	if type(ctor) == "table" then
		contextType = ctor.contextType
		getDerivedStateFromProps = ctor.getDerivedStateFromProps
	end
	local nextContext = emptyContextObject
	if type(contextType) == "table" then
		nextContext = readContext(contextType)
	elseif not disableLegacyContext then
		local nextUnmaskedContext = getUnmaskedContext(workInProgress, ctor, true)
		nextContext = getMaskedContext(workInProgress, nextUnmaskedContext)
	end

	local hasNewLifecycles = getDerivedStateFromProps ~= nil and type(getDerivedStateFromProps) == "function"
		or instance.getSnapshotBeforeUpdate ~= nil and type(instance.getSnapshotBeforeUpdate) == "function"

	if
		not hasNewLifecycles
		and (
			instance.UNSAFE_componentWillReceiveProps ~= nil
			and type(instance.UNSAFE_componentWillReceiveProps) == "function"
			or instance.componentWillReceiveProps ~= nil and type(instance.componentWillReceiveProps) == "function"
		)
		and (unresolvedOldProps ~= unresolvedNewProps or oldContext ~= nextContext)
	then
		callComponentWillReceiveProps(workInProgress, instance, newProps, nextContext)
	end

	resetHasForceUpdateBeforeProcessing()

	local oldState = workInProgress.memoizedState
	instance.state = oldState
	local newState = instance.state
	processUpdateQueue(workInProgress, newProps, instance, renderLanes)
	local newState = workInProgress.memoizedState

	if
		unresolvedOldProps == unresolvedNewProps
		and oldState == newState
		and not hasContextChanged()
		and not checkHasForceUpdateAfterProcessing()
	then
		if
			instance.componentDidUpdate ~= nil
			and type(instance.componentDidUpdate) == "function"
			and (unresolvedOldProps ~= current.memoizedProps or oldState ~= current.memoizedState)
		then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		if
			instance.getSnapshotBeforeUpdate ~= nil
			and type(instance.getSnapshotBeforeUpdate) == "function"
			and (unresolvedOldProps ~= current.memoizedProps or oldState ~= current.memoizedState)
		then
			workInProgress.flags = bit32.bor(workInProgress.flags, Snapshot)
		end

		return false
	end

	if getDerivedStateFromProps ~= nil and type(getDerivedStateFromProps) == "function" then
		applyDerivedStateFromProps(
			workInProgress,
			ctor,
			getDerivedStateFromProps,
			newProps
		)
		newState = workInProgress.memoizedState
	end

	local shouldUpdate = checkHasForceUpdateAfterProcessing() or checkShouldComponentUpdate(
		workInProgress,
		ctor,
		oldProps,
		newProps,
		oldState,
		newState,
		nextContext
	)

	if shouldUpdate then
		if
			not hasNewLifecycles
			and (
				instance.UNSAFE_componentWillUpdate ~= nil and type(instance.UNSAFE_componentWillUpdate) == "function"
				or instance.componentWillUpdate ~= nil and type(instance.componentWillUpdate) == "function"
			)
		then
			if instance.componentWillUpdate ~= nil and type(instance.componentWillUpdate) == "function" then
				instance:componentWillUpdate(newProps, newState, nextContext)
			end

			if
				instance.UNSAFE_componentWillUpdate ~= nil
				and type(instance.UNSAFE_componentWillUpdate) == "function"
			then
				instance:UNSAFE_componentWillUpdate(newProps, newState, nextContext)
			end
		end

		if instance.componentDidUpdate ~= nil and type(instance.componentDidUpdate) == "function" then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		if instance.getSnapshotBeforeUpdate ~= nil and type(instance.getSnapshotBeforeUpdate) == "function" then
			workInProgress.flags = bit32.bor(workInProgress.flags, Snapshot)
		end
	else
		if
			instance.componentDidUpdate ~= nil
			and type(instance.componentDidUpdate) == "function"
			and (unresolvedOldProps ~= current.memoizedProps or oldState ~= current.memoizedState)
		then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		if
			instance.getSnapshotBeforeUpdate ~= nil
			and type(instance.getSnapshotBeforeUpdate) == "function"
			and (unresolvedOldProps ~= current.memoizedProps or oldState ~= current.memoizedState)
		then
			workInProgress.flags = bit32.bor(workInProgress.flags, Snapshot)
		end

		workInProgress.memoizedProps = newProps
		workInProgress.memoizedState = newState
	end

	instance.props = newProps
	instance.state = newState
	instance.context = nextContext

	return shouldUpdate
end

return {
	adoptClassInstance = adoptClassInstance,
	constructClassInstance = constructClassInstance,
	mountClassInstance = mountClassInstance,
	resumeMountClassInstance = resumeMountClassInstance,
	updateClassInstance = updateClassInstance,
	applyDerivedStateFromProps = applyDerivedStateFromProps,
	emptyRefsObject = emptyRefsObject,
}