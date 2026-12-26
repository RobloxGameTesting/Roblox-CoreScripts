-- 8 of 9 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Number = LuauPolyfill.Number
local Error = LuauPolyfill.Error

local console = require(Package.Shared).console

local enableAllocationTrims = require(Package.Shared).ReactFeatureFlags.enableAllocationTrims

local Shared = require(Package.Shared)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberStacknew = require(script.Parent["ReactFiberStack.new"])

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactUpdateQueuenew = require(script.Parent["ReactUpdateQueue.new"])

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)
local isPrimaryRenderer = ReactFiberHostConfig.isPrimaryRenderer
local createCursor = ReactFiberStacknew.createCursor
local push = ReactFiberStacknew.push
local pop = ReactFiberStacknew.pop
local MAX_SIGNED_31_BIT_INT = require(script.Parent.MaxInts).MAX_SIGNED_31_BIT_INT
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local ContextProvider = ReactWorkTags.ContextProvider
local ClassComponent = ReactWorkTags.ClassComponent

local NoLanes = ReactFiberLane.NoLanes
local NoTimestamp = ReactFiberLane.NoTimestamp
local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local includesSomeLane = ReactFiberLane.includesSomeLane
local mergeLanes = ReactFiberLane.mergeLanes
local pickArbitraryLane = ReactFiberLane.pickArbitraryLane

local is = require(Package.Shared).objectIs
local createUpdate = ReactUpdateQueuenew.createUpdate
local ForceUpdate = ReactUpdateQueuenew.ForceUpdate

local exports = {}

local valueCursor = createCursor(nil)

local rendererSigil
if ReactGlobals.__DEV__ then
	rendererSigil = {}
end

local currentlyRenderingFiber
local lastContextDependency
local lastContextWithAllBitsObserved

local isDisallowedContextReadInDEV = false

function exports.resetContextDependencies()
	currentlyRenderingFiber = nil
	lastContextDependency = nil
	lastContextWithAllBitsObserved = nil
	if ReactGlobals.__DEV__ then
		isDisallowedContextReadInDEV = false
	end
end

function exports.enterDisallowedContextReadInDEV()
	if ReactGlobals.__DEV__ then
		isDisallowedContextReadInDEV = true
	end
end

function exports.exitDisallowedContextReadInDEV()
	if ReactGlobals.__DEV__ then
		isDisallowedContextReadInDEV = false
	end
end

function exports.pushProvider(providerFiber, nextValue)
	local context = providerFiber.type._context

	if isPrimaryRenderer then
		push(valueCursor, context._currentValue, providerFiber)

		context._currentValue = nextValue
		if ReactGlobals.__DEV__ then
			if context._currentRenderer ~= nil and context._currentRenderer ~= rendererSigil then
				console.error(
					"Detected multiple renderers concurrently rendering the same context provider. This is currently unsupported."
				)
			end

			context._currentRenderer = rendererSigil
		end
	else
		push(valueCursor, context._currentValue2, providerFiber)

		context._currentValue2 = nextValue
		if ReactGlobals.__DEV__ then
			if context._currentRenderer2 ~= nil and context._currentRenderer2 ~= rendererSigil then
				console.error(
					"Detected multiple renderers concurrently rendering the same context provider. This is currently unsupported."
				)
			end

			context._currentRenderer2 = rendererSigil
		end
	end
end

function exports.popProvider(providerFiber)
	local currentValue = valueCursor.current

	pop(valueCursor, providerFiber)

	local context = providerFiber.type._context
	if isPrimaryRenderer then
		context._currentValue = currentValue
	else
		context._currentValue2 = currentValue
	end
end

function exports.calculateChangedBits(context, newValue, oldValue): number
	if is(oldValue, newValue) then
		return 0
	end

	local changedBits = MAX_SIGNED_31_BIT_INT
	if typeof(context._calculateChangedBits) == "function" then
		changedBits = context._calculateChangedBits(oldValue, newValue)
	end

	return math.floor(changedBits)
end

function exports.scheduleWorkOnParentPath(parent, renderLanes)
	local node = parent
	while node ~= nil do
		local alternate = node.alternate
		if isSubsetOfLanes(node.childLanes, renderLanes) then
			if alternate == nil or isSubsetOfLanes(alternate.childLanes, renderLanes) then
				break
			end
			alternate.childLanes = mergeLanes(alternate.childLanes, renderLanes)
		else
			node.childLanes = mergeLanes(node.childLanes, renderLanes)
			if alternate ~= nil then
				alternate.childLanes = mergeLanes(alternate.childLanes, renderLanes)
			end
		end

		node = node.return_
	end
end

function exports.propagateContextChange(workInProgress, context, changedBits: number, renderLanes)
	local fiber = workInProgress.child
	if fiber ~= nil then
		fiber.return_ = workInProgress
	end
	while fiber ~= nil do
		local nextFiber
		local list = fiber.dependencies
		if list ~= nil then
			nextFiber = fiber.child

			local dependency = list.firstContext
			while dependency ~= nil do
				if dependency.context == context and bit32.band(dependency.observedBits, changedBits) ~= 0 then
					if fiber.tag == ClassComponent then
						local update = createUpdate(NoTimestamp, pickArbitraryLane(renderLanes))
						update.tag = ForceUpdate

						local updateQueue = fiber.updateQueue
						if updateQueue ~= nil then
							local sharedQueue = updateQueue.shared
							local pending = sharedQueue.pending
							if pending == nil then
								update.next = update
							else
								update.next = pending.next
								pending.next = update
							end
							sharedQueue.pending = update
						end
					end

					fiber.lanes = bit32.bor(fiber.lanes, renderLanes)
					local alternate = fiber.alternate
					if alternate ~= nil then
						alternate.lanes = bit32.bor(alternate.lanes, renderLanes)
					end
					exports.scheduleWorkOnParentPath(fiber.return_, renderLanes)

					list.lanes = bit32.bor(list.lanes, renderLanes)
					break
				end

				dependency = dependency.next
			end
		elseif fiber.tag == ContextProvider then
			if fiber.type == workInProgress.type then
				nextFiber = nil
			else
				nextFiber = fiber.child
			end
		else
			nextFiber = fiber.child
		end

		if nextFiber ~= nil then
			nextFiber.return_ = fiber
		else
			nextFiber = fiber
			while nextFiber ~= nil do
				if nextFiber == workInProgress then
					nextFiber = nil
					break
				end
				local sibling = nextFiber.sibling
				if sibling ~= nil then
					sibling.return_ = nextFiber.return_
					nextFiber = sibling
					break
				end

				nextFiber = nextFiber.return_
			end
		end
		fiber = nextFiber
	end
end

function exports.prepareToReadContext(workInProgress, renderLanes, markWorkInProgressReceivedUpdate)
	currentlyRenderingFiber = workInProgress
	lastContextDependency = nil
	lastContextWithAllBitsObserved = nil

	local dependencies = workInProgress.dependencies
	if dependencies ~= nil and dependencies.firstContext ~= nil then
		if includesSomeLane(dependencies.lanes, renderLanes) then
			markWorkInProgressReceivedUpdate()
		end

		dependencies.firstContext = nil
	end
end

function exports.readContext(context, observedBits)
	if ReactGlobals.__DEV__ and isDisallowedContextReadInDEV then
		console.error(
			"Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo()."
		)
	end

	if lastContextWithAllBitsObserved ~= context and observedBits ~= false and observedBits ~= 0 then
		local resolvedObservedBits

		if typeof(observedBits) ~= "number" or observedBits == Number.MAX_SAFE_INTEGER then
			lastContextWithAllBitsObserved = context
			resolvedObservedBits = Number.MAX_SAFE_INTEGER
		else
			resolvedObservedBits = observedBits
		end

		local contextItem
		if enableAllocationTrims then
			contextItem = {
				context = context,
				observedBits = resolvedObservedBits,
			}
		else
			contextItem = {
				context = context,
				observedBits = resolvedObservedBits,
				next = nil,
			}
		end

		if lastContextDependency == nil then
			if currentlyRenderingFiber == nil then
				error(
					Error.new(
						"Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo()."
					)
				)
			end

			lastContextDependency = contextItem
			if enableAllocationTrims then
				local dependencies = currentlyRenderingFiber.dependencies
				if dependencies ~= nil then
					dependencies.lanes = NoLanes
					dependencies.firstContext = contextItem
				else
					currentlyRenderingFiber.dependencies = {
						lanes = NoLanes,
						firstContext = contextItem,
					}
				end
			else
				currentlyRenderingFiber.dependencies = {
					lanes = NoLanes,
					firstContext = contextItem,
					responders = nil,
				}
			end
		else
			lastContextDependency.next = contextItem
			lastContextDependency = contextItem
		end
	end
	return if isPrimaryRenderer then context._currentValue else context._currentValue2
end

return exports