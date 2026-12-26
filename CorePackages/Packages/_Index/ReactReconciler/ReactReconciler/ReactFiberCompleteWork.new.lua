-- 10 of 11 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local function unimplemented(message: string) -- 6 equivalent calls inferred from this helper
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. tostring(message))
	error("FIXME (roblox): " .. message .. " is unimplemented", 2)
end

local Package = script.Parent.Parent

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local OffscreenLane = ReactFiberLane.OffscreenLane

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactFiberOffscreenComponent = require(script.Parent.ReactFiberOffscreenComponent)

local ReactMutableSourcenew = require(script.Parent["ReactMutableSource.new"])

local resetMutableSourceWorkInProgressVersions = ReactMutableSourcenew.resetWorkInProgressVersions

local ReactWorkTags = require(script.Parent.ReactWorkTags)
local IndeterminateComponent = ReactWorkTags.IndeterminateComponent
local FunctionComponent = ReactWorkTags.FunctionComponent
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local HostComponent = ReactWorkTags.HostComponent
local HostText = ReactWorkTags.HostText
local HostPortal = ReactWorkTags.HostPortal
local ContextProvider = ReactWorkTags.ContextProvider
local ContextConsumer = ReactWorkTags.ContextConsumer
local ForwardRef = ReactWorkTags.ForwardRef
local Fragment = ReactWorkTags.Fragment
local Mode = ReactWorkTags.Mode
local Profiler = ReactWorkTags.Profiler
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local SuspenseListComponent = ReactWorkTags.SuspenseListComponent
local MemoComponent = ReactWorkTags.MemoComponent
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local LazyComponent = ReactWorkTags.LazyComponent
local IncompleteClassComponent = ReactWorkTags.IncompleteClassComponent
local FundamentalComponent = ReactWorkTags.FundamentalComponent
local ScopeComponent = ReactWorkTags.ScopeComponent
local Block = ReactWorkTags.Block
local OffscreenComponent = ReactWorkTags.OffscreenComponent
local LegacyHiddenComponent = ReactWorkTags.LegacyHiddenComponent

local ReactFiberSuspenseComponentnew = require(script.Parent["ReactFiberSuspenseComponent.new"])

local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local NoMode = ReactTypeOfMode.NoMode
local ConcurrentMode = ReactTypeOfMode.ConcurrentMode
local BlockingMode = ReactTypeOfMode.BlockingMode
local ProfileMode = ReactTypeOfMode.ProfileMode

local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local Ref = ReactFiberFlags.Ref
local Update = ReactFiberFlags.Update
local HostUpdate = ReactFiberFlags.HostUpdate
local Callback = ReactFiberFlags.Callback
local Passive = ReactFiberFlags.Passive
local Deletion = ReactFiberFlags.Deletion
local NoFlags = ReactFiberFlags.NoFlags
local DidCapture = ReactFiberFlags.DidCapture
local Snapshot = ReactFiberFlags.Snapshot
local MutationMask = ReactFiberFlags.MutationMask
local LayoutMask = ReactFiberFlags.LayoutMask
local PassiveMask = ReactFiberFlags.PassiveMask
local StaticMask = ReactFiberFlags.StaticMask
local PerformedWork = ReactFiberFlags.PerformedWork

local invariant = require(Package.Shared).invariant

local createInstance = ReactFiberHostConfig.createInstance
local createTextInstance = ReactFiberHostConfig.createTextInstance
local appendInitialChild = ReactFiberHostConfig.appendInitialChild
local finalizeInitialChildren = ReactFiberHostConfig.finalizeInitialChildren
local prepareUpdate = ReactFiberHostConfig.prepareUpdate
local supportsMutation = ReactFiberHostConfig.supportsMutation
local supportsPersistence = ReactFiberHostConfig.supportsPersistence

local createContainerChildSet = ReactFiberHostConfig.createContainerChildSet

local finalizeContainerChildren = ReactFiberHostConfig.finalizeContainerChildren

local preparePortalMount = ReactFiberHostConfig.preparePortalMount

local ReactFiberHostContextnew = require(script.Parent["ReactFiberHostContext.new"])
local getRootHostContainer = ReactFiberHostContextnew.getRootHostContainer
local popHostContext = ReactFiberHostContextnew.popHostContext
local getHostContext = ReactFiberHostContextnew.getHostContext
local popHostContainer = ReactFiberHostContextnew.popHostContainer

local ReactFiberSuspenseContextnew = require(script.Parent["ReactFiberSuspenseContext.new"])
local popSuspenseContext = ReactFiberSuspenseContextnew.popSuspenseContext
local suspenseStackCursor = ReactFiberSuspenseContextnew.suspenseStackCursor

local InvisibleParentSuspenseContext = ReactFiberSuspenseContextnew.InvisibleParentSuspenseContext
local hasSuspenseContext = ReactFiberSuspenseContextnew.hasSuspenseContext

local ReactFiberContextnew = require(script.Parent["ReactFiberContext.new"])
local isLegacyContextProvider = ReactFiberContextnew.isContextProvider
local popLegacyContext = ReactFiberContextnew.popContext
local popTopLevelLegacyContextObject = ReactFiberContextnew.popTopLevelContextObject
local popProvider = require(script.Parent["ReactFiberNewContext.new"]).popProvider

local ReactFiberHydrationContextnew = require(script.Parent["ReactFiberHydrationContext.new"])

local prepareToHydrateHostSuspenseInstance = ReactFiberHydrationContextnew.prepareToHydrateHostSuspenseInstance
local popHydrationState = ReactFiberHydrationContextnew.popHydrationState
local resetHydrationState = ReactFiberHydrationContextnew.resetHydrationState

local prepareToHydrateHostInstance = ReactFiberHydrationContextnew.prepareToHydrateHostInstance

local prepareToHydrateHostTextInstance = ReactFiberHydrationContextnew.prepareToHydrateHostTextInstance
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableSchedulerTracing = ReactFeatureFlags.enableSchedulerTracing
local enableSuspenseCallback = ReactFeatureFlags.enableSuspenseCallback
local enableSuspenseServerRenderer = ReactFeatureFlags.enableSuspenseServerRenderer
local enableFundamentalAPI = ReactFeatureFlags.enableFundamentalAPI

local enableProfilerTimer = ReactFeatureFlags.enableProfilerTimer

local ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])

local popRenderLanes = ReactFiberWorkLoop.popRenderLanes

local markSpawnedWork = ReactFiberWorkLoop.markSpawnedWork
local renderDidSuspend = ReactFiberWorkLoop.renderDidSuspend
local renderDidSuspendDelayIfPossible = ReactFiberWorkLoop.renderDidSuspendDelayIfPossible

local NoLanes = ReactFiberLane.NoLanes
local includesSomeLane = ReactFiberLane.includesSomeLane
local mergeLanes = ReactFiberLane.mergeLanes

local ReactProfilerTimernew = require(script.Parent["ReactProfilerTimer.new"])
local transferActualDuration = ReactProfilerTimernew.transferActualDuration

local function markUpdate(workInProgress) -- 7 equivalent calls inferred from this helper
	workInProgress.flags = bit32.bor(workInProgress.flags, Update)
end

local function markRef(workInProgress) -- 2 equivalent calls inferred from this helper
	workInProgress.flags = bit32.bor(workInProgress.flags, Ref)
end

local function hadNoMutationsEffects(current, completedWork): boolean
	if current ~= nil and current.child == completedWork.child then
		return true
	end

	local child = completedWork.child
	while child ~= nil do
		if bit32.band(child.flags, MutationMask) ~= NoFlags then
			return false
		end
		if bit32.band(child.subtreeFlags, MutationMask) ~= NoFlags then
			return false
		end
		child = child.sibling
	end
	return true
end

local appendAllChildren
local updateHostContainer
local updateHostComponent
local updateHostText
if supportsMutation then
	appendAllChildren = function(parent, workInProgress, needsVisibilityToggle: boolean, isHidden: boolean)
		local node = workInProgress.child
		while node ~= nil do
			if node.tag == HostComponent or node.tag == HostText then
				appendInitialChild(parent, node.stateNode)
			elseif enableFundamentalAPI and node.tag == FundamentalComponent then
				appendInitialChild(parent, node.stateNode.instance)
			elseif node.tag ~= HostPortal and node.child ~= nil then
				node.child.return_ = node
				node = node.child
				continue
			end
			if node == workInProgress then
				return
			end
			while node.sibling == nil do
				if node.return_ == nil or node.return_ == workInProgress then
					return
				end
				node = node.return_
			end

			node.sibling.return_ = node.return_
			node = node.sibling
		end
	end

	updateHostContainer = function(_, _) end
	function updateHostComponent(current, workInProgress, type, newProps, rootContainerInstance)
		local oldProps = current.memoizedProps
		if oldProps == newProps then
			return
		end

		local instance = workInProgress.stateNode
		local currentHostContext = getHostContext()

		local updatePayload = prepareUpdate(
			instance,
			type,
			oldProps,
			newProps,
			rootContainerInstance,
			currentHostContext
		)

		if ReactFeatureFlags.enableWorkLoopTrims then
			if updatePayload ~= nil or workInProgress.updateQueue ~= nil then
				workInProgress.updateQueue = updatePayload
			end
		else
			workInProgress.updateQueue = updatePayload
		end

		if updatePayload then
			if ReactFeatureFlags.enableCommitTraversalTrims then
				workInProgress.flags = bit32.bor(workInProgress.flags, HostUpdate)
			else
				markUpdate(workInProgress) -- inferred equivalent call
			end
		end
	end
	function updateHostText(current, workInProgress, oldText: string, newText: string)
		if oldText ~= newText then
			markUpdate(workInProgress) -- inferred equivalent call
		end
	end
elseif supportsPersistence then
	appendAllChildren = function(_, _, _: boolean, _: boolean)
		unimplemented("appendAllChildren") -- inferred equivalent call
	end

	local function appendAllChildrenToContainer(_, _, _: boolean, _: boolean) -- 1 equivalent call inferred from this helper
		unimplemented("appendAllChildrenToContainer") -- inferred equivalent call
	end

	function updateHostContainer(current, workInProgress)
		local portalOrRoot = workInProgress.stateNode
		local childrenUnchanged = hadNoMutationsEffects(current, workInProgress)
		if childrenUnchanged then return end

		local container = portalOrRoot.containerInfo
		local newChildSet = createContainerChildSet(container)
		appendAllChildrenToContainer() -- inferred equivalent call

		portalOrRoot.pendingChildren = newChildSet
		markUpdate(workInProgress) -- inferred equivalent call

		finalizeContainerChildren(container, newChildSet)
	end
else
	updateHostContainer = function(_, _) end
end

local function bubbleProperties(completedWork): boolean
	local didBailout = completedWork.alternate ~= nil and completedWork.alternate.child == completedWork.child

	local newChildLanes = NoLanes
	local subtreeFlags = NoFlags

	if didBailout then
		if enableProfilerTimer and bit32.band(completedWork.mode, ProfileMode) ~= NoMode then
			local treeBaseDuration = completedWork.selfBaseDuration

			local child = completedWork.child
			while child ~= nil do
				newChildLanes = mergeLanes(newChildLanes, mergeLanes(child.lanes, child.childLanes))

				subtreeFlags = bit32.bor(subtreeFlags, bit32.band(child.subtreeFlags, StaticMask))

				subtreeFlags = bit32.bor(subtreeFlags, bit32.band(child.flags, StaticMask))

				treeBaseDuration += child.treeBaseDuration
				child = child.sibling
			end

			completedWork.treeBaseDuration = treeBaseDuration
		else
			local child = completedWork.child
			while child ~= nil do
				newChildLanes = bit32.bor(newChildLanes, bit32.bor(child.lanes, child.childLanes))

				subtreeFlags = bit32.bor(subtreeFlags, bit32.band(child.subtreeFlags, StaticMask))

				subtreeFlags = bit32.bor(subtreeFlags, bit32.band(child.flags, StaticMask))

				child.return_ = completedWork

				child = child.sibling
			end
		end
	else
		if enableProfilerTimer and bit32.band(completedWork.mode, ProfileMode) ~= NoMode then
			local actualDuration = completedWork.actualDuration
			local treeBaseDuration = completedWork.selfBaseDuration

			local child = completedWork.child
			while child ~= nil do
				newChildLanes = mergeLanes(newChildLanes, mergeLanes(child.lanes, child.childLanes))

				subtreeFlags = bit32.bor(subtreeFlags, child.subtreeFlags)
				subtreeFlags = bit32.bor(subtreeFlags, child.flags)

				actualDuration += child.actualDuration

				treeBaseDuration += child.treeBaseDuration
				child = child.sibling
			end

			completedWork.actualDuration = actualDuration
			completedWork.treeBaseDuration = treeBaseDuration
		else
			local child = completedWork.child
			while child ~= nil do
				newChildLanes = bit32.bor(newChildLanes, bit32.bor(child.lanes, child.childLanes))

				subtreeFlags = bit32.bor(subtreeFlags, child.subtreeFlags)
				subtreeFlags = bit32.bor(subtreeFlags, child.flags)

				child.return_ = completedWork

				child = child.sibling
			end
		end
	end
	completedWork.subtreeFlags = bit32.bor(completedWork.subtreeFlags, subtreeFlags)

	completedWork.childLanes = newChildLanes

	return didBailout
end

local function completeWork(current, workInProgress, renderLanes)
	local newProps = workInProgress.pendingProps

	if
		workInProgress.tag == IndeterminateComponent
		or workInProgress.tag == LazyComponent
		or workInProgress.tag == SimpleMemoComponent
		or workInProgress.tag == FunctionComponent
		or workInProgress.tag == ForwardRef
		or workInProgress.tag == Fragment
		or workInProgress.tag == Mode
		or workInProgress.tag == ContextConsumer
		or workInProgress.tag == MemoComponent
	then
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == ClassComponent then
		local Component = workInProgress.type
		if isLegacyContextProvider(Component) then
			popLegacyContext(workInProgress)
		end
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == HostRoot then
		popHostContainer(workInProgress)
		popTopLevelLegacyContextObject(workInProgress)
		resetMutableSourceWorkInProgressVersions()

		local fiberRoot = workInProgress.stateNode
		if fiberRoot.pendingContext then
			fiberRoot.context = fiberRoot.pendingContext
			fiberRoot.pendingContext = nil
		end
		if current == nil or current.child == nil then
			local wasHydrated = popHydrationState(workInProgress)
			if wasHydrated then
				markUpdate(workInProgress) -- inferred equivalent call
			elseif not fiberRoot.hydrate then
				workInProgress.flags = bit32.bor(workInProgress.flags, Snapshot)
			end
		end
		updateHostContainer(current, workInProgress)
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == HostComponent then
		popHostContext(workInProgress)
		local rootContainerInstance = getRootHostContainer()
		local type = workInProgress.type
		if current ~= nil and workInProgress.stateNode ~= nil then
			updateHostComponent(
				current,
				workInProgress,
				type,
				newProps,
				rootContainerInstance
			)

			if current.ref ~= workInProgress.ref then
				markRef(workInProgress) -- inferred equivalent call
			end
		elseif not newProps then
			invariant(
				workInProgress.stateNode ~= nil,
				"We must have new props for new mounts. This error is likely caused by a bug in React. Please file an issue."
			)

			bubbleProperties(workInProgress)
			return nil
		else
			local currentHostContext = getHostContext()

			local wasHydrated = popHydrationState(workInProgress)
			if wasHydrated then
				if prepareToHydrateHostInstance(
					workInProgress,
					rootContainerInstance,
					currentHostContext
				) then
					markUpdate(workInProgress) -- inferred equivalent call
				end
			else
				local instance = createInstance(
					type,
					newProps,
					rootContainerInstance,
					currentHostContext,
					workInProgress
				)

				appendAllChildren(instance, workInProgress, false, false)

				workInProgress.stateNode = instance

				if finalizeInitialChildren(
					instance,
					type,
					newProps,
					rootContainerInstance,
					currentHostContext
				) then
					markUpdate(workInProgress) -- inferred equivalent call
				end
			end

			if workInProgress.ref ~= nil then
				markRef(workInProgress) -- inferred equivalent call
			end
		end
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == HostText then
		if current and workInProgress.stateNode ~= nil then
			local oldText = current.memoizedProps

			updateHostText(current, workInProgress, oldText, newProps)
		else
			if typeof(newProps) ~= "string" then
				invariant(
					workInProgress.stateNode ~= nil,
					"We must have new props for new mounts. This error is likely caused by a bug in React. Please file an issue."
				)
			end

			local rootContainerInstance = getRootHostContainer()
			local currentHostContext = getHostContext()
			local wasHydrated = popHydrationState(workInProgress)
			if wasHydrated then
				if prepareToHydrateHostTextInstance(workInProgress) then
					markUpdate(workInProgress) -- inferred equivalent call
				end
			else
				workInProgress.stateNode = createTextInstance(
					newProps,
					rootContainerInstance,
					currentHostContext,
					workInProgress
				)
			end
		end
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == Profiler then
		local didBailout = bubbleProperties(workInProgress)
		if not didBailout then
			local OnRenderFlag = Update

			local OnPostCommitFlag = Passive
			local subtreeFlags = workInProgress.subtreeFlags
			local flags = workInProgress.flags
			local newFlags = flags

			if bit32.band(flags, PerformedWork) ~= NoFlags or bit32.band(subtreeFlags, PerformedWork) ~= NoFlags then
				newFlags = bit32.bor(newFlags, OnRenderFlag)
			end

			if ReactFeatureFlags.enableCommitTraversalTrims then
				if
					bit32.band(flags, bit32.bor(LayoutMask, Deletion, HostUpdate)) ~= NoFlags
					or bit32.band(subtreeFlags, bit32.bor(LayoutMask, Deletion, HostUpdate)) ~= NoFlags
				then
					newFlags = bit32.bor(newFlags, Callback)
				end
			elseif
				bit32.band(flags, bit32.bor(LayoutMask, Deletion)) ~= NoFlags
				or bit32.band(subtreeFlags, bit32.bor(LayoutMask, Deletion)) ~= NoFlags
			then
				newFlags = bit32.bor(newFlags, Callback)
			end

			if bit32.band(flags, PassiveMask) ~= NoFlags or bit32.band(subtreeFlags, PassiveMask) ~= NoFlags then
				newFlags = bit32.bor(newFlags, OnPostCommitFlag)
			end
			workInProgress.flags = newFlags
		end

		return nil
	elseif workInProgress.tag == SuspenseComponent then
		popSuspenseContext(workInProgress)
		local nextState = workInProgress.memoizedState

		if enableSuspenseServerRenderer and nextState ~= nil and nextState.dehydrated ~= nil then
			if current == nil then
				local wasHydrated = popHydrationState(workInProgress)
				invariant(
					wasHydrated,
					"A dehydrated suspense component was completed without a hydrated node. This is probably a bug in React."
				)

				prepareToHydrateHostSuspenseInstance(workInProgress)
				if enableSchedulerTracing then
					markSpawnedWork(OffscreenLane)
				end
				bubbleProperties(workInProgress)
				if
					enableProfilerTimer
					and bit32.band(workInProgress.mode, ProfileMode) ~= NoMode
					and nextState ~= nil
				then
					local primaryChildFragment = workInProgress.child
					if primaryChildFragment ~= nil then
						workInProgress.treeBaseDuration = primaryChildFragment.treeBaseDuration
					end
				end

				return nil
			end

			resetHydrationState()
			if bit32.band(workInProgress.flags, DidCapture) == NoFlags then
				workInProgress.memoizedState = nil
			end

			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
			bubbleProperties(workInProgress)
			if enableProfilerTimer and bit32.band(workInProgress.mode, ProfileMode) ~= NoMode and nextState ~= nil then
				local primaryChildFragment = workInProgress.child
				if primaryChildFragment ~= nil then
					workInProgress.treeBaseDuration -= primaryChildFragment.treeBaseDuration
				end
			end

			return nil
		end

		if bit32.band(workInProgress.flags, DidCapture) ~= NoFlags then
			workInProgress.lanes = renderLanes

			if enableProfilerTimer and bit32.band(workInProgress.mode, ProfileMode) ~= NoMode then
				transferActualDuration(workInProgress)
			end

			return workInProgress
		end

		local nextDidTimeout = nextState ~= nil
		local prevDidTimeout = false
		if current == nil then
			if workInProgress.memoizedProps.fallback ~= nil then
				popHydrationState(workInProgress)
			end
		else
			local prevState = current.memoizedState
			prevDidTimeout = prevState ~= nil
		end

		if nextDidTimeout and not prevDidTimeout and bit32.band(workInProgress.mode, BlockingMode) ~= NoMode then
			if current == nil and workInProgress.memoizedProps.unstable_avoidThisFallback ~= true or hasSuspenseContext(
				suspenseStackCursor.current,
				InvisibleParentSuspenseContext
			) then
				renderDidSuspend()
			else
				renderDidSuspendDelayIfPossible()
			end
		end

		if supportsPersistence and nextDidTimeout then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		if supportsMutation and (nextDidTimeout or prevDidTimeout) then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		if
			enableSuspenseCallback
			and workInProgress.updateQueue ~= nil
			and workInProgress.memoizedProps.suspenseCallback ~= nil
		then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		bubbleProperties(workInProgress)
		if enableProfilerTimer and bit32.band(workInProgress.mode, ProfileMode) ~= NoMode and nextDidTimeout then
			local primaryChildFragment = workInProgress.child
			if primaryChildFragment ~= nil then
				workInProgress.treeBaseDuration -= primaryChildFragment.treeBaseDuration
			end
		end

		return nil
	elseif workInProgress.tag == HostPortal then
		popHostContainer(workInProgress)
		updateHostContainer(current, workInProgress)
		if current == nil then
			preparePortalMount(workInProgress.stateNode.containerInfo)
		end
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == ContextProvider then
		popProvider(workInProgress)
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == IncompleteClassComponent then
		local Component = workInProgress.type
		if isLegacyContextProvider(Component) then
			popLegacyContext(workInProgress)
		end
		bubbleProperties(workInProgress)
		return nil
	elseif workInProgress.tag == SuspenseListComponent then
		unimplemented("SuspenseListComponent") -- inferred equivalent call
	elseif workInProgress.tag == FundamentalComponent then
		unimplemented("FundamentalComponent") -- inferred equivalent call
	elseif workInProgress.tag == ScopeComponent then
		unimplemented("ScopeComponent") -- inferred equivalent call
	elseif workInProgress.tag == Block then
		unimplemented("Block") -- inferred equivalent call
	elseif workInProgress.tag == OffscreenComponent or workInProgress.tag == LegacyHiddenComponent then
		popRenderLanes(workInProgress)
		local nextState = workInProgress.memoizedState
		local nextIsHidden = nextState ~= nil

		if
			current ~= nil
			and (current.memoizedState ~= nil) ~= nextIsHidden
			and newProps.mode ~= "unstable-defer-without-hiding"
		then
			workInProgress.flags = bit32.bor(workInProgress.flags, Update)
		end

		if not nextIsHidden or includesSomeLane(
			ReactFiberWorkLoop.subtreeRenderLanes,
			OffscreenLane
		) or bit32.band(workInProgress.mode, ConcurrentMode) == NoMode then
			bubbleProperties(workInProgress)
		end

		return nil
	end
	invariant(
		false,
		"Unknown unit of work tag (%s). This error is likely caused by a bug in React. Please file an issue.",
		tostring(workInProgress.tag)
	)
	return nil
end

return { completeWork = completeWork }