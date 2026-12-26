-- 21 of 22 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object
local Array = LuauPolyfill.Array
local inspect = LuauPolyfill.util.inspect

local __DEV__ = ReactGlobals.__DEV__

local console = require(Package.Shared).console

local Shared = require(Package.Shared)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactRootTags = require(script.Parent.ReactRootTags)

local ReactWorkTags = require(script.Parent.ReactWorkTags)

local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactFiberOffscreenComponent = require(script.Parent.ReactFiberOffscreenComponent)

local invariant = require(Package.Shared).invariant
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableProfilerTimer = ReactFeatureFlags.enableProfilerTimer

local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local NoFlags = ReactFiberFlags.NoFlags
local Placement = ReactFiberFlags.Placement
local StaticMask = ReactFiberFlags.StaticMask
local ConcurrentRoot = ReactRootTags.ConcurrentRoot
local BlockingRoot = ReactRootTags.BlockingRoot
local IndeterminateComponent = ReactWorkTags.IndeterminateComponent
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
local DehydratedFragment = ReactWorkTags.DehydratedFragment
local FunctionComponent = ReactWorkTags.FunctionComponent
local MemoComponent = ReactWorkTags.MemoComponent
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local LazyComponent = ReactWorkTags.LazyComponent
local FundamentalComponent = ReactWorkTags.FundamentalComponent
local ScopeComponent = ReactWorkTags.ScopeComponent
local OffscreenComponent = ReactWorkTags.OffscreenComponent
local LegacyHiddenComponent = ReactWorkTags.LegacyHiddenComponent
local getComponentName = require(Package.Shared).getComponentName

local ReactFiberDevToolsHooknew = require(script.Parent["ReactFiberDevToolsHook.new"])
local isDevToolsPresent = ReactFiberDevToolsHooknew.isDevToolsPresent
local ReactFiberHotReloadingnew = require(script.Parent["ReactFiberHotReloading.new"])
local resolveClassForHotReloading = ReactFiberHotReloadingnew.resolveClassForHotReloading

local resolveFunctionForHotReloading = ReactFiberHotReloadingnew.resolveFunctionForHotReloading

local resolveForwardRefForHotReloading = ReactFiberHotReloadingnew.resolveForwardRefForHotReloading
local NoLanes = ReactFiberLane.NoLanes
local NoMode = ReactTypeOfMode.NoMode
local ConcurrentMode = ReactTypeOfMode.ConcurrentMode
local DebugTracingMode = ReactTypeOfMode.DebugTracingMode
local ProfileMode = ReactTypeOfMode.ProfileMode
local StrictMode = ReactTypeOfMode.StrictMode
local BlockingMode = ReactTypeOfMode.BlockingMode
local ReactSymbols = require(Package.Shared).ReactSymbols
local REACT_FORWARD_REF_TYPE = ReactSymbols.REACT_FORWARD_REF_TYPE
local REACT_FRAGMENT_TYPE = ReactSymbols.REACT_FRAGMENT_TYPE
local REACT_ELEMENT_TYPE = ReactSymbols.REACT_ELEMENT_TYPE
local REACT_DEBUG_TRACING_MODE_TYPE = ReactSymbols.REACT_DEBUG_TRACING_MODE_TYPE
local REACT_STRICT_MODE_TYPE = ReactSymbols.REACT_STRICT_MODE_TYPE
local REACT_PROFILER_TYPE = ReactSymbols.REACT_PROFILER_TYPE
local REACT_PROVIDER_TYPE = ReactSymbols.REACT_PROVIDER_TYPE
local REACT_CONTEXT_TYPE = ReactSymbols.REACT_CONTEXT_TYPE
local REACT_SUSPENSE_TYPE = ReactSymbols.REACT_SUSPENSE_TYPE
local REACT_SUSPENSE_LIST_TYPE = ReactSymbols.REACT_SUSPENSE_LIST_TYPE
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE
local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE

local REACT_OFFSCREEN_TYPE = ReactSymbols.REACT_OFFSCREEN_TYPE
local REACT_LEGACY_HIDDEN_TYPE = ReactSymbols.REACT_LEGACY_HIDDEN_TYPE

local createFiberFromProfiler, createFiberFromFragment, createFiberFromSuspense
local createFiberFromOffscreen, createFiberFromLegacyHidden

local debugCounter = 1

local function createFiber(tag, pendingProps, key, mode, elementType, type_, stateNode, lanes)
	local node = {
		tag = tag,
		key = key,
		elementType = elementType,
		type = type_,
		stateNode = stateNode,
		index = 1,

		pendingProps = pendingProps,
		mode = mode,
		flags = NoFlags,
		subtreeFlags = NoFlags,
		lanes = lanes or NoLanes,
		childLanes = NoLanes,
	}

	if enableProfilerTimer then
		node.actualDuration = 0
		node.actualStartTime = -1
		node.selfBaseDuration = 0
		node.treeBaseDuration = 0
	end

	if __DEV__ then
		node._debugID = debugCounter
		debugCounter += 1
		node._debugSource = nil
		node._debugOwner = nil
		node._debugNeedsRemount = false
		node._debugHookTypes = nil
	end

	return node
end

function _shouldConstruct(Component): boolean
	return type(Component) ~= "function" and not not Component.isReactComponent
end

local function isSimpleFunctionComponent(callback): boolean
	return type(callback) == "function"
end

local function resolveLazyComponentTag(Component)
	local typeofComponent = typeof(Component)
	if typeofComponent == "function" then
		return FunctionComponent
	end

	if typeofComponent == "table" then
		if Component.isReactComponent then
			return ClassComponent
		end
		local __typeof = Component["$$typeof"]
		if __typeof == REACT_FORWARD_REF_TYPE then
			return ForwardRef
		end
		if __typeof == REACT_MEMO_TYPE then
			return MemoComponent
		end
	end

	return IndeterminateComponent
end

local function createWorkInProgress(current, pendingProps)
	local workInProgress = current.alternate
	if workInProgress == nil then
		workInProgress = createFiber(
			current.tag,
			pendingProps,
			current.key,
			current.mode,
			current.elementType,
			current.type,
			current.stateNode
		)

		if __DEV__ then
			workInProgress._debugID = current._debugID
			workInProgress._debugSource = current._debugSource
			workInProgress._debugOwner = current._debugOwner
			workInProgress._debugHookTypes = current._debugHookTypes
		end

		workInProgress.alternate = current
		current.alternate = workInProgress
	else
		workInProgress.pendingProps = pendingProps

		workInProgress.type = current.type

		if ReactFeatureFlags.enableWorkLoopTrims then
			workInProgress.subtreeFlags = NoFlags
			if workInProgress.deletions ~= nil then
				workInProgress.deletions = nil
			end
		else
			workInProgress.flags = NoFlags

			workInProgress.subtreeFlags = NoFlags
			workInProgress.deletions = nil
		end

		if enableProfilerTimer then
			workInProgress.actualDuration = 0
			workInProgress.actualStartTime = -1
		end
	end

	workInProgress.flags = bit32.band(current.flags, StaticMask)
	workInProgress.childLanes = current.childLanes
	workInProgress.lanes = current.lanes

	if ReactFeatureFlags.enableWorkLoopTrims then
		if current.child ~= nil or workInProgress.child ~= nil then
			workInProgress.child = current.child
		end
		workInProgress.memoizedProps = current.memoizedProps
		if current.memoizedState ~= nil or workInProgress.memoizedState ~= nil then
			workInProgress.memoizedState = current.memoizedState
		end
		if current.updateQueue ~= nil or workInProgress.updateQueue ~= nil then
			workInProgress.updateQueue = current.updateQueue
		end

		local currentDependencies = current.dependencies
		if currentDependencies == nil then
			if workInProgress.dependencies ~= nil then
				workInProgress.dependencies = nil
			end
		else
			workInProgress.dependencies = {
				lanes = currentDependencies.lanes,
				firstContext = currentDependencies.firstContext,
			}
		end

		if current.sibling ~= nil or workInProgress.sibling ~= nil then
			workInProgress.sibling = current.sibling
		end
		workInProgress.index = current.index
		if current.ref ~= nil or workInProgress.ref ~= nil then
			workInProgress.ref = current.ref
		end
	else
		workInProgress.child = current.child
		workInProgress.memoizedProps = current.memoizedProps
		workInProgress.memoizedState = current.memoizedState
		workInProgress.updateQueue = current.updateQueue

		local currentDependencies = current.dependencies
		if currentDependencies == nil then
			workInProgress.dependencies = nil
		else
			workInProgress.dependencies = {
				lanes = currentDependencies.lanes,
				firstContext = currentDependencies.firstContext,
			}
		end

		workInProgress.sibling = current.sibling
		workInProgress.index = current.index
		workInProgress.ref = current.ref
	end

	if enableProfilerTimer then
		workInProgress.selfBaseDuration = current.selfBaseDuration
		workInProgress.treeBaseDuration = current.treeBaseDuration
	end

	if __DEV__ then
		workInProgress._debugNeedsRemount = current._debugNeedsRemount

		if
			workInProgress.tag == IndeterminateComponent
			or workInProgress.tag == FunctionComponent
			or workInProgress.tag == SimpleMemoComponent
		then
			workInProgress.type = resolveFunctionForHotReloading(current.type)
		elseif workInProgress.tag == ClassComponent then
			workInProgress.type = resolveClassForHotReloading(current.type)
		elseif workInProgress.tag == ForwardRef then
			workInProgress.type = resolveForwardRefForHotReloading(current.type)
		end
	end

	return workInProgress
end

local function resetWorkInProgress(workInProgress, renderLanes)
	workInProgress.flags = bit32.band(workInProgress.flags, bit32.bor(StaticMask, Placement))

	local current = workInProgress.alternate
	if current == nil then
		workInProgress.childLanes = NoLanes
		workInProgress.lanes = renderLanes

		workInProgress.child = nil
		workInProgress.subtreeFlags = NoFlags
		workInProgress.memoizedProps = nil
		workInProgress.memoizedState = nil
		workInProgress.updateQueue = nil

		workInProgress.dependencies = nil

		workInProgress.stateNode = nil

		if enableProfilerTimer then
			workInProgress.selfBaseDuration = 0
			workInProgress.treeBaseDuration = 0
		end
	else
		workInProgress.childLanes = current.childLanes
		workInProgress.lanes = current.lanes

		workInProgress.child = current.child
		workInProgress.subtreeFlags = current.subtreeFlags
		workInProgress.deletions = nil
		workInProgress.memoizedProps = current.memoizedProps
		workInProgress.memoizedState = current.memoizedState
		workInProgress.updateQueue = current.updateQueue

		workInProgress.type = current.type

		local currentDependencies = current.dependencies
		if currentDependencies == nil then
			workInProgress.dependencies = nil
		else
			workInProgress.dependencies = {
				lanes = currentDependencies.lanes,
				firstContext = currentDependencies.firstContext,
			}
		end

		if enableProfilerTimer then
			workInProgress.selfBaseDuration = current.selfBaseDuration
			workInProgress.treeBaseDuration = current.treeBaseDuration
		end
	end

	return workInProgress
end

local function createHostRootFiber(tag)
	local mode
	if tag == ConcurrentRoot then
		mode = bit32.bor(ConcurrentMode, BlockingMode, StrictMode)
	elseif tag == BlockingRoot then
		mode = bit32.bor(BlockingMode, StrictMode)
	else
		mode = NoMode
	end

	if enableProfilerTimer and isDevToolsPresent() then
		mode = bit32.bor(mode, ProfileMode)
	end

	return createFiber(HostRoot, nil, nil, mode)
end

local function createFiberFromTypeAndProps(type_, key: string?, pendingProps, owner, mode, lanes)
	local fiberTag = IndeterminateComponent

	local resolvedType = type_
	local typeOfType_ = type(type_)

	if typeOfType_ == "function" then
		if __DEV__ then
			resolvedType = resolveFunctionForHotReloading(resolvedType)
		end
	elseif typeOfType_ == "table" and type_.isReactComponent then
		fiberTag = ClassComponent
		if __DEV__ then
			resolvedType = resolveClassForHotReloading(resolvedType)
		end
	elseif typeOfType_ == "string" then
		fiberTag = HostComponent
	else
		if type_ == REACT_FRAGMENT_TYPE then
			return createFiberFromFragment(pendingProps.children, mode, lanes, key)
		elseif type_ == REACT_DEBUG_TRACING_MODE_TYPE then
			fiberTag = Mode
			mode = bit32.bor(mode, DebugTracingMode)
		elseif type_ == REACT_STRICT_MODE_TYPE then
			fiberTag = Mode
			mode = bit32.bor(mode, StrictMode)
		elseif type_ == REACT_PROFILER_TYPE then
			return createFiberFromProfiler(pendingProps, mode, lanes, key)
		elseif type_ == REACT_SUSPENSE_TYPE then
			return createFiberFromSuspense(pendingProps, mode, lanes, key)
		elseif type_ == REACT_OFFSCREEN_TYPE then
			return createFiberFromOffscreen(pendingProps, mode, lanes, key)
		elseif type_ == REACT_LEGACY_HIDDEN_TYPE then
			return createFiberFromLegacyHidden(pendingProps, mode, lanes, key)
		else
			local shouldBreak = false
			local type_typeof
			if typeOfType_ == "table" then
				type_typeof = type_["$$typeof"]
				if type_typeof == REACT_PROVIDER_TYPE then
					fiberTag = ContextProvider
					shouldBreak = true
				elseif type_typeof == REACT_CONTEXT_TYPE then
					fiberTag = ContextConsumer
					shouldBreak = true
				elseif type_typeof == REACT_FORWARD_REF_TYPE then
					fiberTag = ForwardRef
					if __DEV__ then
						resolvedType = resolveForwardRefForHotReloading(resolvedType)
					end
					shouldBreak = true
				elseif type_typeof == REACT_MEMO_TYPE then
					fiberTag = MemoComponent
					shouldBreak = true
				elseif type_typeof == REACT_LAZY_TYPE then
					fiberTag = LazyComponent
					resolvedType = nil
					shouldBreak = true
				end
			end

			if not shouldBreak then
				local info = ""
				if __DEV__ then
					if type_ == nil or typeOfType_ == "table" and #Object.keys(type_) == 0 then
						info ..= " You likely forgot to export your component from the file "
							.. "it's defined in, or you might have mixed up default and "
							.. "named imports."
					elseif type_ ~= nil and typeOfType_ == "table" then
						info ..= "\n" .. inspect(type_)
					end
					local ownerName
					if owner then
						ownerName = getComponentName(owner.type)
					end
					if ownerName ~= nil and ownerName ~= "" then
						info ..= "\n\nCheck the render method of `" .. ownerName .. "`."
					elseif owner then
						info ..= "\n" .. inspect(owner)
					end
				end

				local typeString

				if type_ == nil then
					typeString = "nil"
				elseif Array.isArray(type_) then
					typeString = "array"
				elseif typeOfType_ == "table" and type_typeof == REACT_ELEMENT_TYPE then
					typeString = string.format("<%s />", getComponentName(type_.type) or "Unknown")

					info = " Did you accidentally export a JSX literal or Element instead of a component?"
				else
					typeString = typeOfType_
				end

				invariant(
					false,
					"Element type is invalid: expected a string (for built-in components) or a class/function (for composite components) but got: %s.%s",
					typeString,
					info
				)
			end
		end
	end

	local fiber = createFiber(fiberTag, pendingProps, key, mode, type_, resolvedType, nil, lanes)

	if __DEV__ then
		fiber._debugOwner = owner
	end

	return fiber
end

local function createFiberFromElement(element, mode, lanes, keyOverride)
	local owner
	if __DEV__ then
		owner = element._owner
	end
	local type = element.type
	local key
	if ReactFeatureFlags.fixStableKeyMutation and keyOverride ~= nil then
		key = keyOverride
	else
		key = element.key
	end
	local pendingProps = element.props
	local fiber = createFiberFromTypeAndProps(
		type,
		key,
		pendingProps,
		owner,
		mode,
		lanes
	)
	if __DEV__ then
		fiber._debugSource = element._source
		fiber._debugOwner = element._owner
	end
	return fiber
end

function createFiberFromFragment(elements, mode, lanes, key: string?)
	local fiber = createFiber(Fragment, elements, key, mode, nil, nil, nil, lanes)

	return fiber
end

local function createFiberFromFundamental(fundamentalComponent, pendingProps, mode, lanes, key: string?)
	local fiber = createFiber(
		FundamentalComponent,
		pendingProps,
		key,
		mode,
		fundamentalComponent,
		fundamentalComponent,
		nil,
		lanes
	)

	return fiber
end

local function createFiberFromScope(scope, pendingProps, mode, lanes, key: string?)
	local fiber = createFiber(ScopeComponent, pendingProps, key, mode, scope, scope, nil, lanes)

	return fiber
end

function createFiberFromProfiler(pendingProps, mode, lanes, key: string?)
	if __DEV__ and typeof(pendingProps.id) ~= "string" then
		console.error('Profiler must specify an "id" as a prop')
	end

	local fiber = createFiber(
		Profiler,
		pendingProps,
		key,
		bit32.bor(mode, ProfileMode),
		REACT_PROFILER_TYPE,
		REACT_PROFILER_TYPE,
		if enableProfilerTimer then {
			effectDuration = 0,
			passiveEffectDuration = 0,
		} else nil,
		lanes
	)

	return fiber
end

function createFiberFromSuspense(pendingProps, mode, lanes, key: string?)
	local fiber = createFiber(
		SuspenseComponent,
		pendingProps,
		key,
		mode,
		REACT_SUSPENSE_TYPE,
		REACT_SUSPENSE_TYPE,
		nil,
		lanes
	)

	return fiber
end

local function createFiberFromSuspenseList(pendingProps, mode, lanes, key: string?)
	local fiber = createFiber(
		SuspenseListComponent,
		pendingProps,
		key,
		mode,
		REACT_SUSPENSE_LIST_TYPE,
		if __DEV__ then REACT_SUSPENSE_LIST_TYPE else nil,
		nil,
		lanes
	)

	return fiber
end

function createFiberFromOffscreen(pendingProps, mode, lanes, key: string?)
	local fiber = createFiber(
		OffscreenComponent,
		pendingProps,
		key,
		mode,
		REACT_OFFSCREEN_TYPE,
		if __DEV__ then REACT_OFFSCREEN_TYPE else nil,
		nil,
		lanes
	)

	return fiber
end

function createFiberFromLegacyHidden(pendingProps, mode, lanes, key: string?)
	local fiber = createFiber(
		LegacyHiddenComponent,
		pendingProps,
		key,
		mode,
		REACT_LEGACY_HIDDEN_TYPE,
		if __DEV__ then REACT_LEGACY_HIDDEN_TYPE else nil,
		nil,
		lanes
	)

	return fiber
end

local function createFiberFromText(content: string, mode, lanes)
	local fiber = createFiber(HostText, content, nil, mode, nil, nil, nil, lanes)

	return fiber
end

local function createFiberFromHostInstanceForDeletion()
	local fiber = createFiber(HostComponent, nil, nil, NoMode, "DELETED", "DELETED")

	return fiber
end

local function createFiberFromDehydratedFragment(dehydratedNode)
	local fiber = createFiber(DehydratedFragment, nil, nil, NoMode, nil, nil, dehydratedNode)

	return fiber
end

local function createFiberFromPortal(portal, mode, lanes, keyOverride)
	local pendingProps = if portal.children ~= nil then portal.children else {}
	local key
	if ReactFeatureFlags.fixStableKeyMutation and keyOverride ~= nil then
		key = keyOverride
	else
		key = portal.key
	end

	local fiber = createFiber(HostPortal, pendingProps, key, mode, nil, nil, {
		containerInfo = portal.containerInfo,
		pendingChildren = nil,
		implementation = portal.implementation,
	}, lanes)

	return fiber
end

local function assignFiberPropertiesInDEV(target, source)
	if target == nil then
		target = createFiber(IndeterminateComponent, nil, nil, NoMode)
	end

	target.tag = source.tag
	target.key = source.key
	target.elementType = source.elementType
	target.type = source.type
	target.stateNode = source.stateNode
	target.return_ = source.return_
	target.child = source.child
	target.sibling = source.sibling
	target.index = source.index
	target.ref = source.ref
	target.pendingProps = source.pendingProps
	target.memoizedProps = source.memoizedProps
	target.updateQueue = source.updateQueue
	target.memoizedState = source.memoizedState
	target.dependencies = source.dependencies
	target.mode = source.mode
	target.flags = source.flags
	target.subtreeFlags = source.subtreeFlags
	target.deletions = source.deletions
	target.lanes = source.lanes
	target.childLanes = source.childLanes
	target.alternate = source.alternate
	if enableProfilerTimer then
		target.actualDuration = source.actualDuration
		target.actualStartTime = source.actualStartTime
		target.selfBaseDuration = source.selfBaseDuration
		target.treeBaseDuration = source.treeBaseDuration
	end
	target._debugID = source._debugID
	target._debugSource = source._debugSource
	target._debugOwner = source._debugOwner
	target._debugNeedsRemount = source._debugNeedsRemount
	target._debugHookTypes = source._debugHookTypes
	return target
end

return {
	isSimpleFunctionComponent = isSimpleFunctionComponent,
	resolveLazyComponentTag = resolveLazyComponentTag,
	createWorkInProgress = createWorkInProgress,
	resetWorkInProgress = resetWorkInProgress,
	createHostRootFiber = createHostRootFiber,
	createFiberFromTypeAndProps = createFiberFromTypeAndProps,
	createFiberFromElement = createFiberFromElement,
	createFiberFromFragment = createFiberFromFragment,
	createFiberFromFundamental = createFiberFromFundamental,
	createFiberFromSuspense = createFiberFromSuspense,
	createFiberFromSuspenseList = createFiberFromSuspenseList,
	createFiberFromOffscreen = createFiberFromOffscreen,
	createFiberFromLegacyHidden = createFiberFromLegacyHidden,
	createFiberFromText = createFiberFromText,
	createFiberFromHostInstanceForDeletion = createFiberFromHostInstanceForDeletion,
	createFiberFromDehydratedFragment = createFiberFromDehydratedFragment,
	createFiberFromPortal = createFiberFromPortal,
	assignFiberPropertiesInDEV = assignFiberPropertiesInDEV,
}