-- 49 of 50 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local function unimplemented(message: string)
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. tostring(message))
	error("FIXME (roblox): " .. message .. " is unimplemented", 2)
end

local runDepth = 0

local function isCallable(value): boolean -- 2 equivalent calls inferred from this helper
	if typeof(value) == "function" then
		return true
	end
	if typeof(value) == "table" then
		local mt = getmetatable(value)
		if mt and rawget(mt, "__call") then
			return true
		end
		if value._isMockFunction then
			return true
		end
	end
	return false
end

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)

local console = require(Package.Shared).console
local LuauPolyfill = require(Package.LuauPolyfill)
local Error = LuauPolyfill.Error
local Set = LuauPolyfill.Set

local __DEV__ = ReactGlobals.__DEV__
local __YOLO__ = ReactGlobals.__YOLO__

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

require(script.Parent.ReactInternalTypes)

require(script.Parent["ReactFiberSuspenseComponent.new"])

local ReactUpdateQueuenew = require(script.Parent["ReactUpdateQueue.new"])

require(Package.Shared)

require(script.Parent.ReactFiberOffscreenComponent)

local ReactHookEffectTags = require(script.Parent.ReactHookEffectTags)

local Schedule_tracing_wrap = require(Package.Scheduler).tracing.unstable_wrap
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableSchedulerTracing = ReactFeatureFlags.enableSchedulerTracing
local enableProfilerTimer = ReactFeatureFlags.enableProfilerTimer
local enableProfilerCommitHooks = ReactFeatureFlags.enableProfilerCommitHooks

local enableSuspenseCallback = ReactFeatureFlags.enableSuspenseCallback

local enableDoubleInvokingEffects = ReactFeatureFlags.enableDoubleInvokingEffects
local enableNewTreeCleanupPath = ReactFeatureFlags.enableNewTreeCleanupPath
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local FunctionComponent = ReactWorkTags.FunctionComponent
local ForwardRef = ReactWorkTags.ForwardRef
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local HostComponent = ReactWorkTags.HostComponent
local HostText = ReactWorkTags.HostText
local HostPortal = ReactWorkTags.HostPortal
local Profiler = ReactWorkTags.Profiler
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local DehydratedFragment = ReactWorkTags.DehydratedFragment
local IncompleteClassComponent = ReactWorkTags.IncompleteClassComponent
local MemoComponent = ReactWorkTags.MemoComponent
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local SuspenseListComponent = ReactWorkTags.SuspenseListComponent
local FundamentalComponent = ReactWorkTags.FundamentalComponent
local ScopeComponent = ReactWorkTags.ScopeComponent
local Block = ReactWorkTags.Block
local OffscreenComponent = ReactWorkTags.OffscreenComponent
local LegacyHiddenComponent = ReactWorkTags.LegacyHiddenComponent
local ReactErrorUtils = require(Package.Shared).ReactErrorUtils
local invokeGuardedCallback = ReactErrorUtils.invokeGuardedCallback
local hasCaughtError = ReactErrorUtils.hasCaughtError
local clearCaughtError = ReactErrorUtils.clearCaughtError
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local NoFlags = ReactFiberFlags.NoFlags
local ContentReset = ReactFiberFlags.ContentReset
local Placement = ReactFiberFlags.Placement
local Snapshot = ReactFiberFlags.Snapshot
local Update = ReactFiberFlags.Update
local Callback = ReactFiberFlags.Callback
local LayoutMask = ReactFiberFlags.LayoutMask
local PassiveMask = ReactFiberFlags.PassiveMask
local Ref = ReactFiberFlags.Ref
local getComponentName = require(Package.Shared).getComponentName
local invariant = require(Package.Shared).invariant
local describeError = require(Package.Shared).describeError
local ReactCurrentFiber = require(script.Parent.ReactCurrentFiber)

local currentDebugFiberInDEV = ReactCurrentFiber.current
local resetCurrentDebugFiberInDEV = ReactCurrentFiber.resetCurrentFiber
local setCurrentDebugFiberInDEV = ReactCurrentFiber.setCurrentFiber

local onCommitUnmount = require(script.Parent["ReactFiberDevToolsHook.new"]).onCommitUnmount

local resolveDefaultProps = require(script.Parent["ReactFiberLazyComponent.new"]).resolveDefaultProps
local ReactProfilerTimernew = require(script.Parent["ReactProfilerTimer.new"])
local startLayoutEffectTimer = ReactProfilerTimernew.startLayoutEffectTimer
local recordPassiveEffectDuration = ReactProfilerTimernew.recordPassiveEffectDuration
local recordLayoutEffectDuration = ReactProfilerTimernew.recordLayoutEffectDuration
local startPassiveEffectTimer = ReactProfilerTimernew.startPassiveEffectTimer
local getCommitTime = ReactProfilerTimernew.getCommitTime
local ProfileMode = require(script.Parent.ReactTypeOfMode).ProfileMode
local commitUpdateQueue = ReactUpdateQueuenew.commitUpdateQueue
local getPublicInstance = ReactFiberHostConfig.getPublicInstance
local supportsMutation = ReactFiberHostConfig.supportsMutation

local skipHostSiblingLookup = ReactFeatureFlags.enableSkipHostSiblingLookup
	and ReactFiberHostConfig.supportsChildOrdering == false
local supportsPersistence = ReactFiberHostConfig.supportsPersistence
local supportsHydration = ReactFiberHostConfig.supportsHydration
local commitMount = ReactFiberHostConfig.commitMount
local commitUpdate = ReactFiberHostConfig.commitUpdate
local resetTextContent = ReactFiberHostConfig.resetTextContent
local commitTextUpdate = ReactFiberHostConfig.commitTextUpdate
local appendChild = ReactFiberHostConfig.appendChild
local appendChildToContainer = ReactFiberHostConfig.appendChildToContainer
local insertBefore = ReactFiberHostConfig.insertBefore
local insertInContainerBefore = ReactFiberHostConfig.insertInContainerBefore
local removeChild = ReactFiberHostConfig.removeChild
local removeChildFromContainer = ReactFiberHostConfig.removeChildFromContainer

local hideInstance = ReactFiberHostConfig.hideInstance
local hideTextInstance = ReactFiberHostConfig.hideTextInstance
local unhideInstance = ReactFiberHostConfig.unhideInstance
local unhideTextInstance = ReactFiberHostConfig.unhideTextInstance

local commitHydratedSuspenseInstance = ReactFiberHostConfig.commitHydratedSuspenseInstance
local clearContainer = ReactFiberHostConfig.clearContainer

local ReactFiberWorkLoop

local function resolveRetryWakeable(boundaryFiber, wakeable)
	if not ReactFiberWorkLoop then
		ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
	end
	ReactFiberWorkLoop.resolveRetryWakeable(boundaryFiber, wakeable)
end

local function markCommitTimeOfFallback() -- 1 equivalent call inferred from this helper
	if not ReactFiberWorkLoop then
		ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
	end
	ReactFiberWorkLoop.markCommitTimeOfFallback()
end

local function schedulePassiveEffectCallback()
	console.warn(
		"ReactFiberCommitWork: schedulePassiveEffectCallback causes a dependency cycle\n" .. debug.traceback()
	)
end

local function captureCommitPhaseError(rootFiber, sourceFiber, error_)
	console.warn("ReactFiberCommitWork: captureCommitPhaseError causes a dependency cycle")
	error(error_)
end

local NoHookEffect = ReactHookEffectTags.NoFlags
local HookHasEffect = ReactHookEffectTags.HasEffect
local HookLayout = ReactHookEffectTags.Layout
local HookPassive = ReactHookEffectTags.Passive

local didWarnAboutReassigningPropsRef
local function didWarnAboutReassigningProps()
	if not didWarnAboutReassigningPropsRef then
		didWarnAboutReassigningPropsRef = require(script.Parent["ReactFiberBeginWork.new"]).didWarnAboutReassigningProps
	end
	return didWarnAboutReassigningPropsRef
end

local isHostParent, insertOrAppendPlacementNode, insertOrAppendPlacementNodeIntoContainer
local commitLayoutEffectsForHostRoot, commitLayoutEffectsForHostComponent
local commitLayoutEffectsForClassComponent, unmountHostComponents

local nearestProfilerOnStack

local function callComponentWillUnmountWithTimer(current, instance)
	instance.props = current.memoizedProps
	instance.state = current.memoizedState

	if enableProfilerTimer and enableProfilerCommitHooks and bit32.band(current.mode, ProfileMode) ~= 0 then
		local ok, exception = xpcall(function()
			startLayoutEffectTimer()

			instance:componentWillUnmount()
		end, describeError)

		recordLayoutEffectDuration(current)

		if not ok then
			error(exception)
		end
	else
		instance:componentWillUnmount()
	end
end

function safelyCallComponentWillUnmount(current, instance, nearestMountedAncestor)
	local ok, error_ = xpcall(callComponentWillUnmountWithTimer, describeError, current, instance)

	if not ok then
		captureCommitPhaseError(current, nearestMountedAncestor, error_)
	end
end

local function safelyDetachRef(current, nearestMountedAncestor) -- 2 equivalent calls inferred from this helper
	local ref = current.ref
	if ref ~= nil then
		if typeof(ref) == "function" then
			local ok, error_ = xpcall(ref, describeError)
			if not ok then
				captureCommitPhaseError(current, nearestMountedAncestor, error_)
			end
		else
			ref.current = nil
		end
	end
end

local function safelyCallDestroy(current, nearestMountedAncestor, destroy) -- 3 equivalent calls inferred from this helper
	local ok, error_ = xpcall(destroy, describeError)
	if not ok then
		captureCommitPhaseError(current, nearestMountedAncestor, error_)
	end
end

local function commitBeforeMutationLifeCycles(current, finishedWork)
	if
		finishedWork.tag == FunctionComponent
		or finishedWork.tag == ForwardRef
		or finishedWork.tag == SimpleMemoComponent
		or finishedWork.tag == Block
	then
		return
	elseif finishedWork.tag == ClassComponent then
		if bit32.band(finishedWork.flags, Snapshot) ~= 0 and current ~= nil then
			local prevProps = current.memoizedProps
			local prevState = current.memoizedState
			local instance = finishedWork.stateNode

			if __DEV__ and finishedWork.type == finishedWork.elementType and not didWarnAboutReassigningProps then
				if instance.props ~= finishedWork.memoizedProps then
					console.error(
						"Expected %s props to match memoized props before getSnapshotBeforeUpdate. This might either be because of a bug in React, or because a component reassigns its own `this.props`. Please file an issue.",
						getComponentName(finishedWork.type) or "instance"
					)
				end
				if instance.state ~= finishedWork.memoizedState then
					console.error(
						"Expected %s state to match memoized state before getSnapshotBeforeUpdate. This might either be because of a bug in React, or because a component reassigns its own `this.state`. Please file an issue.",
						getComponentName(finishedWork.type) or "instance"
					)
				end
			end

			local snapshot = instance:getSnapshotBeforeUpdate(
				finishedWork.elementType == finishedWork.type and prevProps
					or resolveDefaultProps(finishedWork.type, prevProps),
				prevState
			)

			instance.__reactInternalSnapshotBeforeUpdate = snapshot
		end

		return
	elseif finishedWork.tag == HostRoot then
		if supportsMutation and bit32.band(finishedWork.flags, Snapshot) ~= 0 then
			local root = finishedWork.stateNode
			clearContainer(root.containerInfo)
		end

		return
	elseif
		finishedWork.tag == HostComponent
		or finishedWork.tag == HostText
		or finishedWork.tag == HostPortal
		or finishedWork.tag == IncompleteClassComponent
	then
		return
	end
	invariant(
		false,
		"This unit of work tag should not have side-effects. This error is likely caused by a bug in React. Please file an issue."
	)
end

local function commitHookEffectListUnmount(flags, finishedWork, nearestMountedAncestor)
	local updateQueue = finishedWork.updateQueue
	local lastEffect
	if updateQueue ~= nil then
		lastEffect = updateQueue.lastEffect
	end

	if lastEffect ~= nil then
		local firstEffect = lastEffect.next
		local effect = firstEffect
		repeat
			if bit32.band(effect.tag, flags) == flags then
				local destroy = effect.destroy
				if ReactFeatureFlags.enableWorkLoopTrims then
					if destroy ~= nil then
						effect.destroy = nil
					end
				else
					effect.destroy = nil
				end
				if destroy ~= nil then
					safelyCallDestroy(finishedWork, nearestMountedAncestor, destroy) -- inferred equivalent call
				end
			end
			effect = effect.next
		until effect == firstEffect
	end
end

local function commitHookEffectListMount(flags, finishedWork)
	local updateQueue = finishedWork.updateQueue
	local lastEffect = if updateQueue ~= nil then updateQueue.lastEffect else nil
	if lastEffect ~= nil then
		local firstEffect = lastEffect.next
		local effect = firstEffect
		repeat
			if bit32.band(effect.tag, flags) == flags then
				local create = effect.create
				if ReactFeatureFlags.enableWorkLoopTrims then
					local newDestroy = create()
					if newDestroy ~= nil or effect.destroy ~= nil then
						effect.destroy = newDestroy
					end
				else
					effect.destroy = create()
				end

				if __DEV__ then
					local destroy = effect.destroy
					if destroy ~= nil and typeof(destroy) ~= "function" then
						local addendum = destroy == nil
							and " You returned nil. If your effect does not require clean up, return nil (or nothing)."
							or typeof(destroy.andThen) == "function"
								and "\n\nIt looks like you wrote useEffect(Promise.new(function() --[[...]] end) or returned a Promise. Instead, write the async function inside your effect and call it immediately:\n\nuseEffect(function()\n  function fetchData()\n    -- You can await here\n    local response = MyAPI.getData(someId):await()\n    -- ...\n  end\n  fetchData()\nend, {someId}) -- Or {} if effect doesn't need props or state\n\nLearn more about data fetching with Hooks: https://reactjs.org/link/hooks-data-fetching"
							or " You returned: " .. destroy

						console.error(
							"An effect function must not return anything besides a function, which is used for clean-up.%s",
							addendum
						)
					end
				end
			end
			effect = effect.next
		until effect == firstEffect
	end
end

function commitProfilerPassiveEffect(finishedRoot, finishedWork)
	if enableProfilerTimer and enableProfilerCommitHooks and finishedWork.tag == Profiler then
		local passiveEffectDuration = finishedWork.stateNode.passiveEffectDuration

		local id = finishedWork.memoizedProps.id
		local onPostCommit = finishedWork.memoizedProps.onPostCommit

		local commitTime = getCommitTime()

		if typeof(onPostCommit) == "function" then
			if enableSchedulerTracing then
				onPostCommit(
					id,
					finishedWork.alternate == nil and "mount" or "update",
					passiveEffectDuration,
					commitTime,
					finishedRoot.memoizedInteractions
				)
			else
				onPostCommit(
					id,
					finishedWork.alternate == nil and "mount" or "update",
					passiveEffectDuration,
					commitTime
				)
			end
		end
	end
end

local function recursivelyCommitLayoutEffects(
	finishedWork,
	finishedRoot,
	_captureCommitPhaseError,
	_schedulePassiveEffectCallback
)
	if _captureCommitPhaseError ~= nil then
		captureCommitPhaseError = _captureCommitPhaseError
	end
	if _schedulePassiveEffectCallback ~= nil then
		schedulePassiveEffectCallback = _schedulePassiveEffectCallback
	end
	local flags = finishedWork.flags
	local tag = finishedWork.tag
	if tag == Profiler then
		local prevProfilerOnStack
		if enableProfilerTimer and enableProfilerCommitHooks then
			prevProfilerOnStack = nearestProfilerOnStack
			nearestProfilerOnStack = finishedWork
		end

		if ReactFeatureFlags.enableCommitTraversalTrims then
			local child
			local prevCurrentFiberInDEV = bit32.band(finishedWork.subtreeFlags, LayoutMask)
			if prevCurrentFiberInDEV ~= NoFlags then
				child = finishedWork.child
			else
				child = nil
			end
			while child ~= nil do
				if
					bit32.band(bit32.bor(child.flags, child.subtreeFlags), LayoutMask) ~= NoFlags
					or child.tag == Profiler
				then
					if __DEV__ then
						setCurrentDebugFiberInDEV(child)
						invokeGuardedCallback(
							nil,
							recursivelyCommitLayoutEffects,
							nil,
							child,
							finishedRoot,
							captureCommitPhaseError,
							schedulePassiveEffectCallback
						)
						if hasCaughtError() then
							local error_ = clearCaughtError()
							captureCommitPhaseError(child, finishedWork, error_)
						end
						if currentDebugFiberInDEV ~= nil then
							setCurrentDebugFiberInDEV(currentDebugFiberInDEV)
						else
							resetCurrentDebugFiberInDEV()
						end
					else
						local ok, error_ = xpcall(
							recursivelyCommitLayoutEffects,
							describeError,
							child,
							finishedRoot,
							captureCommitPhaseError,
							schedulePassiveEffectCallback
						)

						if not ok then
							captureCommitPhaseError(child, finishedWork, error_)
						end
					end
				end
				child = child.sibling
			end
		else
			local child = finishedWork.child
			while child ~= nil do
				local primarySubtreeFlags = bit32.band(finishedWork.subtreeFlags, LayoutMask)
				if primarySubtreeFlags ~= NoFlags then
					if __DEV__ then
						setCurrentDebugFiberInDEV(child)
						invokeGuardedCallback(
							nil,
							recursivelyCommitLayoutEffects,
							nil,
							child,
							finishedRoot,
							captureCommitPhaseError,
							schedulePassiveEffectCallback
						)
						if hasCaughtError() then
							local error_ = clearCaughtError()
							captureCommitPhaseError(child, finishedWork, error_)
						end
						if currentDebugFiberInDEV ~= nil then
							setCurrentDebugFiberInDEV(currentDebugFiberInDEV)
						else
							resetCurrentDebugFiberInDEV()
						end
					else
						local ok, error_ = xpcall(
							recursivelyCommitLayoutEffects,
							describeError,
							child,
							finishedRoot,
							captureCommitPhaseError,
							schedulePassiveEffectCallback
						)

						if not ok then
							captureCommitPhaseError(child, finishedWork, error_)
						end
					end
				end
				child = child.sibling
			end
		end

		local primaryFlags = bit32.band(flags, bit32.bor(Update, Callback))
		if primaryFlags ~= NoFlags and enableProfilerTimer then
			if __DEV__ then
				setCurrentDebugFiberInDEV(finishedWork)
				invokeGuardedCallback(
					nil,
					commitLayoutEffectsForProfiler,
					nil,
					finishedWork,
					finishedRoot
				)
				if hasCaughtError() then
					local error_ = clearCaughtError()
					captureCommitPhaseError(
						finishedWork,
						finishedWork.return_,
						error_
					)
				end
				if currentDebugFiberInDEV ~= nil then
					setCurrentDebugFiberInDEV(currentDebugFiberInDEV)
				else
					resetCurrentDebugFiberInDEV()
				end
			else
				local ok, error_ = xpcall(
					commitLayoutEffectsForProfiler,
					describeError,
					finishedWork,
					finishedRoot
				)

				if not ok then
					captureCommitPhaseError(
						finishedWork,
						finishedWork.return_,
						error_
					)
				end
			end
		end

		if enableProfilerTimer and enableProfilerCommitHooks then
			if prevProfilerOnStack ~= nil then
				prevProfilerOnStack.stateNode.effectDuration += finishedWork.stateNode.effectDuration
			end

			nearestProfilerOnStack = prevProfilerOnStack
		end
	else
		if ReactFeatureFlags.enableCommitTraversalTrims then
			local child
			local bits = bit32.band(finishedWork.subtreeFlags, LayoutMask)
			if bits ~= NoFlags then
				child = finishedWork.child
			else
				child = nil
			end
			while child ~= nil do
				if
					bit32.band(bit32.bor(child.flags, child.subtreeFlags), LayoutMask) ~= NoFlags
					or child.tag == Profiler
				then
					if __DEV__ then
						local prevCurrentFiberInDEV = ReactCurrentFiber.current
						setCurrentDebugFiberInDEV(child)

						if runDepth < 20 then
							runDepth += 1
							invokeGuardedCallback(
								nil,
								recursivelyCommitLayoutEffects,
								nil,
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)
							runDepth -= 1

							if hasCaughtError() then
								local error_ = clearCaughtError()
								captureCommitPhaseError(child, finishedWork, error_)
							end
						else
							recursivelyCommitLayoutEffects(
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)
						end
						if prevCurrentFiberInDEV ~= nil then
							setCurrentDebugFiberInDEV(prevCurrentFiberInDEV)
						else
							resetCurrentDebugFiberInDEV()
						end
					else
						local ok
						local error_
						if not __YOLO__ and runDepth < 20 then
							runDepth += 1

							ok, error_ = xpcall(
								recursivelyCommitLayoutEffects,
								describeError,
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)

							runDepth -= 1
						else
							ok = true
							recursivelyCommitLayoutEffects(
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)
						end

						if not ok then
							captureCommitPhaseError(child, finishedWork, error_)
						end
					end
				end
				child = child.sibling
			end
		else
			local child = finishedWork.child
			while child ~= nil do
				local primarySubtreeFlags = bit32.band(finishedWork.subtreeFlags, LayoutMask)
				if primarySubtreeFlags ~= NoFlags then
					if __DEV__ then
						local prevCurrentFiberInDEV = ReactCurrentFiber.current
						setCurrentDebugFiberInDEV(child)

						if runDepth < 20 then
							runDepth += 1
							invokeGuardedCallback(
								nil,
								recursivelyCommitLayoutEffects,
								nil,
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)
							runDepth -= 1

							if hasCaughtError() then
								local error_ = clearCaughtError()
								captureCommitPhaseError(child, finishedWork, error_)
							end
						else
							recursivelyCommitLayoutEffects(
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)
						end
						if prevCurrentFiberInDEV ~= nil then
							setCurrentDebugFiberInDEV(prevCurrentFiberInDEV)
						else
							resetCurrentDebugFiberInDEV()
						end
					else
						local ok
						local error_
						if not __YOLO__ and runDepth < 20 then
							runDepth += 1

							ok, error_ = xpcall(
								recursivelyCommitLayoutEffects,
								describeError,
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)

							runDepth -= 1
						else
							ok = true
							recursivelyCommitLayoutEffects(
								child,
								finishedRoot,
								captureCommitPhaseError,
								schedulePassiveEffectCallback
							)
						end

						if not ok then
							captureCommitPhaseError(child, finishedWork, error_)
						end
					end
				end
				child = child.sibling
			end
		end

		local primaryFlags = bit32.band(flags, bit32.bor(Update, Callback))
		if primaryFlags ~= NoFlags then
			if tag == FunctionComponent or tag == ForwardRef or tag == SimpleMemoComponent or tag == Block then
				if
					enableProfilerTimer
					and enableProfilerCommitHooks
					and bit32.band(finishedWork.mode, ProfileMode) ~= 0
				then
					local ok, error_ = xpcall(function()
						startLayoutEffectTimer()
						commitHookEffectListMount(
							bit32.bor(HookLayout, HookHasEffect),
							finishedWork
						)
					end, describeError)

					recordLayoutEffectDuration(finishedWork)
					if not ok then
						error(error_)
					end
				else
					commitHookEffectListMount(
						bit32.bor(HookLayout, HookHasEffect),
						finishedWork
					)
				end

				if bit32.band(finishedWork.subtreeFlags, PassiveMask) ~= NoFlags then
					schedulePassiveEffectCallback()
				end
			elseif tag == ClassComponent then
				commitLayoutEffectsForClassComponent(finishedWork)
			elseif tag == HostRoot then
				commitLayoutEffectsForHostRoot(finishedWork)
			elseif tag == HostComponent then
				commitLayoutEffectsForHostComponent(finishedWork)
			elseif tag == SuspenseComponent then
				commitSuspenseHydrationCallbacks(finishedRoot, finishedWork)
			elseif
				tag ~= FundamentalComponent
				and tag ~= HostPortal
				and tag ~= HostText
				and tag ~= IncompleteClassComponent
				and tag ~= LegacyHiddenComponent
				and tag ~= OffscreenComponent
				and tag ~= ScopeComponent
				and tag ~= SuspenseListComponent
			then
				invariant(
					false,
					"This unit of work tag should not have side-effects. This error is likely caused by a bug in React. Please file an issue."
				)
			end
		end

		if bit32.band(flags, Ref) ~= 0 then
			commitAttachRef(finishedWork)
		end
	end
end

function commitLayoutEffectsForProfiler(finishedWork, finishedRoot)
	if enableProfilerTimer then
		local flags = finishedWork.flags
		local current = finishedWork.alternate

		local onCommit = finishedWork.memoizedProps.onCommit
		local onRender = finishedWork.memoizedProps.onRender
		local effectDuration = finishedWork.stateNode.effectDuration

		local commitTime = getCommitTime()

		local OnCommitFlag = Callback

		if bit32.band(flags, Update) ~= NoFlags and isCallable(onRender) then -- inferred equivalent call
			if enableSchedulerTracing then
				onRender(
					finishedWork.memoizedProps.id,
					current == nil and "mount" or "update",
					finishedWork.actualDuration,
					finishedWork.treeBaseDuration,
					finishedWork.actualStartTime,
					commitTime,
					finishedRoot.memoizedInteractions
				)
			else
				onRender(
					finishedWork.memoizedProps.id,
					current == nil and "mount" or "update",
					finishedWork.actualDuration,
					finishedWork.treeBaseDuration,
					finishedWork.actualStartTime,
					commitTime
				)
			end
		end

		if enableProfilerCommitHooks and bit32.band(flags, OnCommitFlag) ~= NoFlags and isCallable(onCommit) then -- inferred equivalent call
			if enableSchedulerTracing then
				onCommit(
					finishedWork.memoizedProps.id,
					current == nil and "mount" or "update",
					effectDuration,
					commitTime,
					finishedRoot.memoizedInteractions
				)
			else
				onCommit(
					finishedWork.memoizedProps.id,
					current == nil and "mount" or "update",
					effectDuration,
					commitTime
				)
			end
		end
	end
end

function commitLayoutEffectsForClassComponent(finishedWork)
	local instance = finishedWork.stateNode
	local current = finishedWork.alternate
	if bit32.band(finishedWork.flags, Update) ~= 0 then
		if current == nil then
			if __DEV__ and finishedWork.type == finishedWork.elementType and not didWarnAboutReassigningProps then
				if instance.props ~= finishedWork.memoizedProps then
					console.error(
						"Expected %s props to match memoized props before componentDidMount. This might either be because of a bug in React, or because a component reassigns its own `this.props`. Please file an issue.",
						getComponentName(finishedWork.type) or "instance"
					)
				end
				if instance.state ~= finishedWork.memoizedState then
					console.error(
						"Expected %s state to match memoized state before componentDidMount. This might either be because of a bug in React, or because a component reassigns its own `this.state`. Please file an issue.",
						getComponentName(finishedWork.type) or "instance"
					)
				end
			end

			if
				enableProfilerTimer
				and enableProfilerCommitHooks
				and bit32.band(finishedWork.mode, ProfileMode) ~= 0
			then
				local ok, result = xpcall(function()
					startLayoutEffectTimer()

					instance:componentDidMount()
				end, describeError)

				recordLayoutEffectDuration(finishedWork)
				if not ok then
					error(result)
				end
			else
				instance:componentDidMount()
			end
		else
			local prevProps = finishedWork.elementType == finishedWork.type and current.memoizedProps
				or resolveDefaultProps(finishedWork.type, current.memoizedProps)
			local prevState = current.memoizedState

			if __DEV__ and finishedWork.type == finishedWork.elementType and not didWarnAboutReassigningProps then
				if instance.props ~= finishedWork.memoizedProps then
					console.error(
						"Expected %s props to match memoized props before componentDidUpdate. This might either be because of a bug in React, or because a component reassigns its own `this.props`. Please file an issue.",
						getComponentName(finishedWork.type) or "instance"
					)
				end
				if instance.state ~= finishedWork.memoizedState then
					console.error(
						"Expected %s state to match memoized state before componentDidUpdate. This might either be because of a bug in React, or because a component reassigns its own `this.state`. Please file an issue.",
						getComponentName(finishedWork.type) or "instance"
					)
				end
			end

			if
				enableProfilerTimer
				and enableProfilerCommitHooks
				and bit32.band(finishedWork.mode, ProfileMode) ~= 0
			then
				local ok, result = xpcall(function()
					startLayoutEffectTimer()

					instance:componentDidUpdate(
						prevProps,
						prevState,
						instance.__reactInternalSnapshotBeforeUpdate
					)
				end, describeError)

				recordLayoutEffectDuration(finishedWork)
				if not ok then
					error(result)
				end
			else
				instance:componentDidUpdate(
					prevProps,
					prevState,
					instance.__reactInternalSnapshotBeforeUpdate
				)
			end
		end
	end

	local updateQueue = finishedWork.updateQueue
	if updateQueue ~= nil then
		if __DEV__ and finishedWork.type == finishedWork.elementType and not didWarnAboutReassigningProps then
			if instance.props ~= finishedWork.memoizedProps then
				console.error(
					"Expected %s props to match memoized props before processing the update queue. This might either be because of a bug in React, or because a component reassigns its own `this.props`. Please file an issue.",
					getComponentName(finishedWork.type) or "instance"
				)
			end
			if instance.state ~= finishedWork.memoizedState then
				console.error(
					"Expected %s state to match memoized state before processing the update queue. This might either be because of a bug in React, or because a component reassigns its own `this.state`. Please file an issue.",
					getComponentName(finishedWork.type) or "instance"
				)
			end
		end

		commitUpdateQueue(finishedWork, updateQueue, instance)
	end
end

function commitLayoutEffectsForHostRoot(finishedWork)
	local updateQueue = finishedWork.updateQueue
	if updateQueue ~= nil then
		local instance
		if finishedWork.child ~= nil then
			local child = finishedWork.child
			if child.tag == HostComponent then
				instance = getPublicInstance(child.stateNode)
			elseif child.tag == ClassComponent then
				instance = child.stateNode
			end
		end
		commitUpdateQueue(finishedWork, updateQueue, instance)
	end
end

function commitLayoutEffectsForHostComponent(finishedWork)
	local instance = finishedWork.stateNode
	local current = finishedWork.alternate

	if current == nil and bit32.band(finishedWork.flags, Update) ~= 0 then
		local type = finishedWork.type
		local props = finishedWork.memoizedProps
		commitMount(instance, type, props, finishedWork)
	end
end

local function hideOrUnhideAllChildren(finishedWork, isHidden)
	if supportsMutation then
		local node = finishedWork
		while true do
			if node.tag == HostComponent then
				local instance = node.stateNode
				if isHidden then
					hideInstance(instance)
				else
					unhideInstance(node.stateNode, node.memoizedProps)
				end
			elseif node.tag == HostText then
				local instance = node.stateNode
				if isHidden then
					hideTextInstance(instance)
				else
					unhideTextInstance(instance, node.memoizedProps)
				end
			elseif
				(
					node.tag ~= OffscreenComponent and node.tag ~= LegacyHiddenComponent
					or node.memoizedState == nil
					or node == finishedWork
				)
				and node.child ~= nil
			then
				node.child.return_ = node
				node = node.child
				continue
			end
			if node == finishedWork then
				return
			end
			while node.sibling == nil do
				if node.return_ == nil or node.return_ == finishedWork then
					return
				end
				node = node.return_
			end

			node.sibling.return_ = node.return_

			node = node.sibling
		end
	end
end

function commitAttachRef(finishedWork)
	local ref = finishedWork.ref
	if ref ~= nil then
		local instance = finishedWork.stateNode

		local instanceToUse
		if finishedWork.tag == HostComponent then
			instanceToUse = getPublicInstance(instance)
		else
			instanceToUse = instance
		end

		if typeof(ref) == "function" then
			ref(instanceToUse)
		else
			if __DEV__ and typeof(ref) ~= "table" then
				console.error(
					"Unexpected ref object provided for %s. Use either a ref-setter function or React.createRef().",
					getComponentName(finishedWork.type) or "instance"
				)
				return
			end

			ref.current = instanceToUse
		end
	end
end

function commitDetachRef(current)
	local currentRef = current.ref
	if currentRef ~= nil then
		if typeof(currentRef) == "function" then
			currentRef(nil)
		else
			currentRef.current = nil
		end
	end
end

local function commitUnmount(finishedRoot, current, nearestMountedAncestor, renderPriorityLevel)
	onCommitUnmount(current)

	if
		current.tag == FunctionComponent
		or current.tag == ForwardRef
		or current.tag == MemoComponent
		or current.tag == SimpleMemoComponent
		or current.tag == Block
	then
		local updateQueue = current.updateQueue
		if updateQueue ~= nil then
			local lastEffect = updateQueue.lastEffect
			if lastEffect ~= nil then
				local firstEffect = lastEffect.next

				local effect = firstEffect
				repeat
					if effect.destroy ~= nil and bit32.band(effect.tag, HookLayout) ~= NoHookEffect then
						if
							enableProfilerTimer
							and enableProfilerCommitHooks
							and bit32.band(current.mode, ProfileMode) ~= 0
						then
							startLayoutEffectTimer()

							safelyCallDestroy(current, nearestMountedAncestor, effect.destroy) -- inferred equivalent call

							recordLayoutEffectDuration(current)
						else
							safelyCallDestroy(current, nearestMountedAncestor, effect.destroy) -- inferred equivalent call
						end
					end

					effect = effect.next
				until effect == firstEffect
			end
		end
	elseif current.tag == ClassComponent then
		safelyDetachRef(current, nearestMountedAncestor) -- inferred equivalent call
		local instance = current.stateNode
		if typeof(instance.componentWillUnmount) == "function" then
			safelyCallComponentWillUnmount(current, instance, nearestMountedAncestor)
		end
	elseif current.tag == HostComponent then
		safelyDetachRef(current, nearestMountedAncestor) -- inferred equivalent call
	elseif current.tag == HostPortal then
		if supportsMutation then
			unmountHostComponents(
				finishedRoot,
				current,
				nearestMountedAncestor,
				renderPriorityLevel
			)
		elseif supportsPersistence then
			unimplemented("emptyPortalContainer")
		end
	end
end

local function commitNestedUnmounts(finishedRoot, root, nearestMountedAncestor, renderPriorityLevel)
	local node = root
	while true do
		commitUnmount(finishedRoot, node, nearestMountedAncestor, renderPriorityLevel)

		if node.child ~= nil and (not supportsMutation or node.tag ~= HostPortal) then
			node.child.return_ = node
			node = node.child
		else
			if node == root then
				return
			end
			while node.sibling == nil do
				if node.return_ == nil or node.return_ == root then
					return
				end
				node = node.return_
			end
			node.sibling.return_ = node.return_
			node = node.sibling
		end
	end
end

local function detachFiberMutation(fiber) -- 2 equivalent calls inferred from this helper
	local alternate = fiber.alternate
	if alternate ~= nil then
		alternate.return_ = nil
		if not enableNewTreeCleanupPath then
			fiber.alternate = nil
		end
	end
	fiber.return_ = nil
end

local function getHostParentFiber(fiber)
	local parent = fiber.return_
	while parent ~= nil do
		if isHostParent(parent) then
			return parent
		end
		parent = parent.return_
	end

	error(
		Error.new(
			"Expected to find a host parent. This error is likely caused by a bug in React. Please file an issue."
		)
	)
end

function isHostParent(fiber): boolean
	return fiber.tag == HostComponent or fiber.tag == HostRoot or fiber.tag == HostPortal
end

local function getHostSibling(fiber)
	local node = fiber

	while true do
		local continueOuter = false

		while node.sibling == nil do
			if node.return_ == nil or isHostParent(node.return_) then
				return nil
			end

			node = node.return_
		end
		node.sibling.return_ = node.return_
		node = node.sibling

		while node.tag ~= HostComponent and node.tag ~= HostText and node.tag ~= DehydratedFragment do
			if bit32.band(node.flags, Placement) ~= 0 then
				continueOuter = true
				break
			end

			if node.child == nil or node.tag == HostPortal then
				continueOuter = true
				break
			end
			node.child.return_ = node
			node = node.child
		end

		if not continueOuter and bit32.band(node.flags, Placement) == 0 then
			return node.stateNode
		end
	end
end

local function commitPlacement(finishedWork)
	if not supportsMutation then
		return
	end

	local parentFiber = getHostParentFiber(finishedWork)

	local parent
	local isContainer
	local parentStateNode = parentFiber.stateNode
	if parentFiber.tag == HostComponent then
		parent = parentStateNode
		isContainer = false
	elseif parentFiber.tag == HostRoot then
		parent = parentStateNode.containerInfo
		isContainer = true
	elseif parentFiber.tag == HostPortal then
		parent = parentStateNode.containerInfo
		isContainer = true
	else
		invariant(
			false,
			"Invalid host parent fiber. This error is likely caused by a bug in React. Please file an issue."
		)
	end

	if bit32.band(parentFiber.flags, ContentReset) ~= 0 then
		resetTextContent(parent)

		parentFiber.flags = bit32.band(parentFiber.flags, bit32.bnot(ContentReset))
	end

	local before = if skipHostSiblingLookup then nil else getHostSibling(finishedWork)

	if isContainer then
		insertOrAppendPlacementNodeIntoContainer(finishedWork, before, parent)
	else
		insertOrAppendPlacementNode(finishedWork, before, parent)
	end
end

function insertOrAppendPlacementNodeIntoContainer(node, before, parent)
	local tag = node.tag
	if tag == HostComponent or tag == HostText then
		local stateNode = node.stateNode
		if before then
			insertInContainerBefore(parent, stateNode, before)
		else
			appendChildToContainer(parent, stateNode)
		end
	elseif tag == HostPortal then
		return
	else
		local child = node.child
		if child ~= nil then
			insertOrAppendPlacementNodeIntoContainer(child, before, parent)
			local sibling = child.sibling
			while sibling ~= nil do
				insertOrAppendPlacementNodeIntoContainer(sibling, before, parent)
				sibling = sibling.sibling
			end
		end
	end
end

function insertOrAppendPlacementNode(node, before, parent)
	local tag = node.tag
	if tag == HostComponent or tag == HostText then
		local stateNode = node.stateNode
		if before then
			insertBefore(parent, stateNode, before)
		else
			appendChild(parent, stateNode)
		end
	elseif tag == HostPortal then
		return
	else
		local child = node.child
		if child ~= nil then
			insertOrAppendPlacementNode(child, before, parent)
			local sibling = child.sibling
			while sibling ~= nil do
				insertOrAppendPlacementNode(sibling, before, parent)
				sibling = sibling.sibling
			end
		end
	end
end

function unmountHostComponents(finishedRoot, current, nearestMountedAncestor, renderPriorityLevel)
	local node = current

	local currentParentIsValid = false

	local currentParent
	local currentParentIsContainer

	while true do
		if not currentParentIsValid then
			local parent = node.return_

			while true do
				if parent == nil then
					error(
						Error.new(
							"Expected to find a host parent. This error is likely caused by a bug in React. Please file an issue."
						)
					)
				end

				local parentStateNode = parent.stateNode
				if parent.tag == HostComponent then
					currentParent = parentStateNode
					currentParentIsContainer = false
					break
				elseif parent.tag == HostRoot then
					currentParent = parentStateNode.containerInfo
					currentParentIsContainer = true
					break
				elseif parent.tag == HostPortal then
					currentParent = parentStateNode.containerInfo
					currentParentIsContainer = true
					break
				end

				parent = parent.return_
			end
			currentParentIsValid = true
		end

		if node.tag == HostComponent or node.tag == HostText then
			commitNestedUnmounts(
				finishedRoot,
				node,
				nearestMountedAncestor,
				renderPriorityLevel
			)

			if currentParentIsContainer then
				removeChildFromContainer(currentParent, node.stateNode)
			else
				removeChild(currentParent, node.stateNode)
			end
		elseif node.tag == HostPortal then
			if node.child ~= nil then
				currentParent = node.stateNode.containerInfo
				currentParentIsContainer = true

				node.child.return_ = node
				node = node.child
				continue
			end
		else
			commitUnmount(finishedRoot, node, nearestMountedAncestor, renderPriorityLevel)

			if node.child ~= nil then
				node.child.return_ = node
				node = node.child
				continue
			end
		end
		if node == current then
			return
		end
		while node.sibling == nil do
			if node.return_ == nil or node.return_ == current then
				return
			end

			node = node.return_
			if node.tag == HostPortal then
				currentParentIsValid = false
			end
		end

		node.sibling.return_ = node.return_
		node = node.sibling
	end
end

local function commitDeletion(finishedRoot, current, nearestMountedAncestor, renderPriorityLevel)
	unmountHostComponents(
		finishedRoot,
		current,
		nearestMountedAncestor,
		renderPriorityLevel
	)

	local alternate
	if not enableNewTreeCleanupPath then
		alternate = current.alternate
	end
	detachFiberMutation(current) -- inferred equivalent call
	if not enableNewTreeCleanupPath and alternate ~= nil then
		detachFiberMutation(alternate) -- inferred equivalent call
	end
end

local function commitWork(current, finishedWork)
	if
		finishedWork.tag == FunctionComponent
		or finishedWork.tag == ForwardRef
		or finishedWork.tag == MemoComponent
		or finishedWork.tag == SimpleMemoComponent
		or finishedWork.tag == Block
	then
		if enableProfilerTimer and enableProfilerCommitHooks and bit32.band(finishedWork.mode, ProfileMode) ~= 0 then
			local ok, result = xpcall(function()
				startLayoutEffectTimer()
				commitHookEffectListUnmount(
					bit32.bor(HookLayout, HookHasEffect),
					finishedWork,
					finishedWork.return_
				)
			end, describeError)

			recordLayoutEffectDuration(finishedWork)
			if not ok then
				error(result)
			end
		else
			commitHookEffectListUnmount(
				bit32.bor(HookLayout, HookHasEffect),
				finishedWork,
				finishedWork.return_
			)
		end
		return
	elseif finishedWork.tag == ClassComponent then
		return
	elseif finishedWork.tag == HostComponent then
		local instance = finishedWork.stateNode
		if instance ~= nil then
			local newProps = finishedWork.memoizedProps

			local oldProps = if current then current.memoizedProps else newProps

			local type = finishedWork.type

			local updatePayload = finishedWork.updateQueue
			finishedWork.updateQueue = nil
			if updatePayload ~= nil then
				commitUpdate(
					instance,
					updatePayload,
					type,
					oldProps,
					newProps,
					finishedWork
				)
			end
		end
		return
	elseif finishedWork.tag == HostText then
		invariant(
			finishedWork.stateNode ~= nil,
			"This should have a text node initialized. This error is likely caused by a bug in React. Please file an issue."
		)

		local textInstance = finishedWork.stateNode
		local newText = finishedWork.memoizedProps

		local oldText
		if current ~= nil then
			local oldText2 = current.memoizedProps
			oldText = newText
		end
		commitTextUpdate(textInstance, oldText, newText)
		return
	elseif finishedWork.tag == HostRoot then
		if supportsHydration then
			local root = finishedWork.stateNode
			if root.hydrate then
				root.hydrate = false
				unimplemented("commitWork: HostRoot: commitHydratedContainer")
			end
		end

		return
	elseif finishedWork.tag == Profiler then
		return
	elseif finishedWork.tag == SuspenseComponent then
		commitSuspenseComponent(finishedWork)
		attachSuspenseRetryListeners(finishedWork)
		return
	elseif finishedWork.tag == SuspenseListComponent then
		unimplemented("commitWork: SuspenseListComponent")
	elseif finishedWork.tag == IncompleteClassComponent then
		return
	elseif finishedWork.tag == OffscreenComponent or finishedWork.tag == LegacyHiddenComponent then
		local newState = finishedWork.memoizedState
		hideOrUnhideAllChildren(finishedWork, newState ~= nil)
		return
	end
	invariant(
		false,
		"This unit of work tag should not have side-effects. This error is likely caused by a bug in React. Please file an issue."
	)
end

function commitSuspenseComponent(finishedWork)
	local newState = finishedWork.memoizedState

	if newState ~= nil then
		markCommitTimeOfFallback() -- inferred equivalent call

		if supportsMutation then
			local primaryChildParent = finishedWork.child
			hideOrUnhideAllChildren(primaryChildParent, true)
		end
	end

	if enableSuspenseCallback and newState ~= nil then
		local suspenseCallback = finishedWork.memoizedProps.suspenseCallback
		if typeof(suspenseCallback) == "function" then
			local wakeables = finishedWork.updateQueue
			if wakeables ~= nil then
				suspenseCallback(table.clone(wakeables))
			end
		elseif __DEV__ and suspenseCallback ~= nil then
			console.error(
				"Unexpected type for suspenseCallback: %s",
				tostring(suspenseCallback)
			)
		end
	end
end

function commitSuspenseHydrationCallbacks(finishedRoot, finishedWork)
	if not supportsHydration then
		return
	end
	local newState = finishedWork.memoizedState
	if newState == nil then
		local current = finishedWork.alternate
		if current ~= nil then
			local prevState = current.memoizedState
			if prevState ~= nil then
				local suspenseInstance = prevState.dehydrated
				if suspenseInstance ~= nil then
					commitHydratedSuspenseInstance(suspenseInstance)
					if enableSuspenseCallback then
						local hydrationCallbacks = finishedRoot.hydrationCallbacks
						if hydrationCallbacks ~= nil then
							local onHydrated = hydrationCallbacks.onHydrated
							if onHydrated then
								onHydrated(suspenseInstance)
							end
						end
					end
				end
			end
		end
	end
end

function attachSuspenseRetryListeners(finishedWork)
	local wakeables = finishedWork.updateQueue
	if wakeables ~= nil then
		finishedWork.updateQueue = nil
		local retryCache = finishedWork.stateNode
		if retryCache == nil then
			finishedWork.stateNode = Set.new()
			retryCache = finishedWork.stateNode
		end

		for wakeable, _ in wakeables do
			local function retry()
				return resolveRetryWakeable(finishedWork, wakeable)
			end

			if not retryCache:has(wakeable) then
				if enableSchedulerTracing and wakeable.__reactDoNotTraceInteractions ~= true then
					retry = Schedule_tracing_wrap(retry)
				end

				retryCache:add(wakeable)
				wakeable:andThen(function()
					return retry()
				end, function()
					return retry()
				end)
			end
		end
	end
end

function isSuspenseBoundaryBeingHidden(current, finishedWork): boolean
	if current ~= nil then
		local oldState = current.memoizedState
		if oldState == nil or oldState.dehydrated ~= nil then
			local newState = finishedWork.memoizedState
			return newState ~= nil and newState.dehydrated == nil
		end
	end
	return false
end

function commitResetTextContent(current)
	if not supportsMutation then
		return
	end
	resetTextContent(current.stateNode)
end

local function commitPassiveUnmount(finishedWork)
	if
		finishedWork.tag == FunctionComponent
		or finishedWork.tag == ForwardRef
		or finishedWork.tag == SimpleMemoComponent
		or finishedWork.tag == Block
	then
		if enableProfilerTimer and enableProfilerCommitHooks and bit32.band(finishedWork.mode, ProfileMode) ~= 0 then
			startPassiveEffectTimer()
			commitHookEffectListUnmount(
				bit32.bor(HookPassive, HookHasEffect),
				finishedWork,
				finishedWork.return_
			)
			recordPassiveEffectDuration(finishedWork)
		else
			commitHookEffectListUnmount(
				bit32.bor(HookPassive, HookHasEffect),
				finishedWork,
				finishedWork.return_
			)
		end
	end
end

local function commitPassiveUnmountInsideDeletedTree(current, nearestMountedAncestor)
	if
		current.tag == FunctionComponent
		or current.tag == ForwardRef
		or current.tag == SimpleMemoComponent
		or current.tag == Block
	then
		if enableProfilerTimer and enableProfilerCommitHooks and bit32.band(current.mode, ProfileMode) ~= 0 then
			startPassiveEffectTimer()
			commitHookEffectListUnmount(HookPassive, current, nearestMountedAncestor)
			recordPassiveEffectDuration(current)
		else
			commitHookEffectListUnmount(HookPassive, current, nearestMountedAncestor)
		end
	end
end

local function commitPassiveMount(finishedRoot, finishedWork)
	if
		finishedWork.tag == FunctionComponent
		or finishedWork.tag == ForwardRef
		or finishedWork.tag == SimpleMemoComponent
		or finishedWork.tag == Block
	then
		if enableProfilerTimer and enableProfilerCommitHooks and bit32.band(finishedWork.mode, ProfileMode) ~= 0 then
			startPassiveEffectTimer()

			local ok, error_ = xpcall(
				commitHookEffectListMount,
				describeError,
				bit32.bor(HookPassive, HookHasEffect),
				finishedWork
			)

			recordPassiveEffectDuration(finishedWork)
			if not ok then
				error(error_)
			end
		else
			commitHookEffectListMount(bit32.bor(HookPassive, HookHasEffect), finishedWork)
		end
	elseif finishedWork.tag == Profiler then
		commitProfilerPassiveEffect(finishedRoot, finishedWork)
	end
end

function invokeLayoutEffectMountInDEV(fiber)
	if __DEV__ and enableDoubleInvokingEffects then
		if
			fiber.tag == FunctionComponent
			or fiber.tag == ForwardRef
			or fiber.tag == SimpleMemoComponent
			or fiber.tag == Block
		then
			invokeGuardedCallback(
				nil,
				commitHookEffectListMount,
				nil,
				bit32.bor(HookLayout, HookHasEffect),
				fiber
			)
			if hasCaughtError() then
				local mountError = clearCaughtError()
				captureCommitPhaseError(fiber, fiber.return_, mountError)
			end
		end
		return
	end
	if fiber.tag == ClassComponent then
		local instance = fiber.stateNode
		invokeGuardedCallback(nil, instance.componentDidMount, instance)
		if hasCaughtError() then
			local mountError = clearCaughtError()
			captureCommitPhaseError(fiber, fiber.return_, mountError)
		end
	end
end

function invokePassiveEffectMountInDEV(fiber)
	if
		__DEV__
		and enableDoubleInvokingEffects
		and (
			fiber.tag == FunctionComponent
			or fiber.tag == ForwardRef
			or fiber.tag == SimpleMemoComponent
			or fiber.tag == Block
		)
	then
		invokeGuardedCallback(
			nil,
			commitHookEffectListMount,
			nil,
			bit32.bor(HookPassive, HookHasEffect),
			fiber
		)
		if hasCaughtError() then
			local mountError = clearCaughtError()
			captureCommitPhaseError(fiber, fiber.return_, mountError)
		end
	end
end

function invokeLayoutEffectUnmountInDEV(fiber)
	if __DEV__ and enableDoubleInvokingEffects then
		if
			fiber.tag == FunctionComponent
			or fiber.tag == ForwardRef
			or fiber.tag == SimpleMemoComponent
			or fiber.tag == Block
		then
			invokeGuardedCallback(
				nil,
				commitHookEffectListUnmount,
				nil,
				bit32.bor(HookLayout, HookHasEffect),
				fiber,
				fiber.return_
			)
			if hasCaughtError() then
				local unmountError = clearCaughtError()
				captureCommitPhaseError(fiber, fiber.return_, unmountError)
			end
		end
		return
	end
	if fiber.tag == ClassComponent then
		local instance = fiber.stateNode
		if typeof(instance.componentWillUnmount) == "function" then
			safelyCallComponentWillUnmount(fiber, instance, fiber.return_)
		end
	end
end

function invokePassiveEffectUnmountInDEV(fiber)
	if
		__DEV__
		and enableDoubleInvokingEffects
		and (
			fiber.tag == FunctionComponent
			or fiber.tag == ForwardRef
			or fiber.tag == SimpleMemoComponent
			or fiber.tag == Block
		)
	then
		invokeGuardedCallback(
			nil,
			commitHookEffectListUnmount,
			nil,
			bit32.bor(HookPassive, HookHasEffect),
			fiber,
			fiber.return_
		)
		if hasCaughtError() then
			local unmountError = clearCaughtError()
			captureCommitPhaseError(fiber, fiber.return_, unmountError)
		end
	end
end

return {
	safelyCallDestroy = safelyCallDestroy,
	commitBeforeMutationLifeCycles = commitBeforeMutationLifeCycles,
	commitResetTextContent = commitResetTextContent,
	commitPlacement = commitPlacement,
	commitDeletion = commitDeletion,
	commitWork = commitWork,
	commitAttachRef = commitAttachRef,
	commitDetachRef = commitDetachRef,
	commitPassiveUnmount = commitPassiveUnmount,
	commitPassiveUnmountInsideDeletedTree = commitPassiveUnmountInsideDeletedTree,
	commitPassiveMount = commitPassiveMount,
	invokeLayoutEffectMountInDEV = invokeLayoutEffectMountInDEV,
	invokeLayoutEffectUnmountInDEV = invokeLayoutEffectUnmountInDEV,
	invokePassiveEffectMountInDEV = invokePassiveEffectMountInDEV,
	invokePassiveEffectUnmountInDEV = invokePassiveEffectUnmountInDEV,
	isSuspenseBoundaryBeingHidden = isSuspenseBoundaryBeingHidden,
	recursivelyCommitLayoutEffects = recursivelyCommitLayoutEffects,
}