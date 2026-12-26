-- 11 of 13 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: scheduleFibersWithFamiliesRecursively, the main chunk

local Package = script.Parent.Parent

local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local WeakSet = LuauPolyfill.Set

local Shared = require(Package.Shared)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactFiberLane = require(script.Parent.ReactFiberLane)
local SyncLane = ReactFiberLane.SyncLane
local NoTimestamp = ReactFiberLane.NoTimestamp
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local ClassComponent = ReactWorkTags.ClassComponent
local FunctionComponent = ReactWorkTags.FunctionComponent
local ForwardRef = ReactWorkTags.ForwardRef
local HostComponent = ReactWorkTags.HostComponent
local HostPortal = ReactWorkTags.HostPortal
local HostRoot = ReactWorkTags.HostRoot
local MemoComponent = ReactWorkTags.MemoComponent
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local ReactSymbols = require(Package.Shared).ReactSymbols
local REACT_FORWARD_REF_TYPE = ReactSymbols.REACT_FORWARD_REF_TYPE
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE
local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE

local __DEV__ = ReactGlobals.__DEV__

local resolveFamily

local failedBoundaries

local New = {}

local findChildHostInstancesForFiberShallowly, findHostInstancesForFiberShallowly
local findHostInstancesForMatchingFibersRecursively, scheduleFibersWithFamiliesRecursively

function New.setRefreshHandler(refreshHandler)
	if __DEV__ then
		resolveFamily = refreshHandler
	end
end

local function resolveFunctionForHotReloading(type) -- 1 equivalent call inferred from this helper
	if __DEV__ then
		if resolveFamily == nil then
			return type
		end
		local family = resolveFamily(type)
		if family == nil then
			return type
		end

		return family.current
	end
	return type
end

New.resolveFunctionForHotReloading = resolveFunctionForHotReloading

local function resolveClassForHotReloading(render) -- 1 equivalent call inferred from this helper
	return resolveFunctionForHotReloading(render) -- inferred equivalent call
end

New.resolveClassForHotReloading = resolveClassForHotReloading

function New.resolveForwardRefForHotReloading(type)
	if __DEV__ then
		if resolveFamily == nil then
			return type
		end
		local family = resolveFamily(type)
		if family == nil then
			if type ~= nil and typeof(type.render) == "function" then
				local currentRender = resolveClassForHotReloading(type.render) -- inferred equivalent call
				if type.render ~= currentRender then
					local syntheticType = {
						["$$typeof"] = REACT_FORWARD_REF_TYPE,
						render = currentRender,
						displayName = nil,
					}
					if type.displayName ~= nil then
						syntheticType.displayName = type.displayName
					end
					return syntheticType
				end
			end
			return type
		end

		return family.current
	end
	return type
end

function New.isCompatibleFamilyForHotReloading(fiber, element): boolean
	if __DEV__ then
		if resolveFamily == nil then
			return false
		end

		local prevType = fiber.elementType
		local nextType = element.type

		local needsCompareFamilies = false

		local __typeofNextType
		if typeof(nextType) == "table" and nextType ~= nil then
			__typeofNextType = nextType["$$typeof"]
		end

		local condition_ = fiber.tag
		if condition_ == ClassComponent then
			if typeof(nextType) == "function" then
				needsCompareFamilies = true
			end
		elseif condition_ == FunctionComponent then
			if typeof(nextType) == "function" or __typeofNextType == REACT_LAZY_TYPE then
				needsCompareFamilies = true
			end
		elseif condition_ == ForwardRef then
			if __typeofNextType == REACT_FORWARD_REF_TYPE or __typeofNextType == REACT_LAZY_TYPE then
				needsCompareFamilies = true
			end
		elseif condition_ == MemoComponent or condition_ == SimpleMemoComponent then
			if __typeofNextType == REACT_MEMO_TYPE or __typeofNextType == REACT_LAZY_TYPE then
				needsCompareFamilies = true
			end
		else
			return false
		end

		if needsCompareFamilies then
			local prevFamily = resolveFamily(prevType)
			if prevFamily ~= nil and prevFamily == resolveFamily(nextType) then
				return true
			end
		end
		return false
	end
	return false
end

function New.markFailedErrorBoundaryForHotReloading(fiber)
	if __DEV__ then
		if resolveFamily == nil then
			return
		end

		if failedBoundaries == nil then
			failedBoundaries = WeakSet.new()
		end

		failedBoundaries:add(fiber)
	end
end

function New.scheduleRefresh(root, update)
	if __DEV__ then
		if resolveFamily == nil then
			return
		end

		local staleFamilies, updatedFamilies = update.staleFamilies, update.updatedFamilies
		local ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
		local flushPassiveEffects = ReactFiberWorkLoop.flushPassiveEffects
		local flushSync = ReactFiberWorkLoop.flushSync
		flushPassiveEffects()
		flushSync(function()
			scheduleFibersWithFamiliesRecursively(
				root.current,
				updatedFamilies,
				staleFamilies
			)
		end)
	end
end

function New.scheduleRoot(root, element)
	if __DEV__ then
		local emptyContextObject = require(script.Parent["ReactFiberContext.new"]).emptyContextObject
		if root.context ~= emptyContextObject then
			return
		end

		local ReactFiberWorkLoop = require(script.Parent["ReactFiberWorkLoop.new"])
		local flushPassiveEffects = ReactFiberWorkLoop.flushPassiveEffects
		local flushSync = ReactFiberWorkLoop.flushSync
		flushPassiveEffects()
		flushSync(function()
			local updateContainer = require(script.Parent["ReactFiberReconciler.new"]).updateContainer
			updateContainer(element, root, nil, nil)
		end)
	end
end

function scheduleFibersWithFamiliesRecursively(current, updatedFamilies, staleFamilies)
	if __DEV__ then
		local alternate = current.alternate
		local child = current.child
		local sibling = current.sibling
		local tag = current.tag
		local kind = current.type
		local v

		if tag == FunctionComponent or tag == SimpleMemoComponent or tag == ClassComponent then
			v = kind
		elseif tag == ForwardRef then
			v = kind.render
		end

		if resolveFamily == nil then
			error(Error.new("Expected resolveFamily to be set during hot reload."))
		end
		local flag = false
		local flag2 = false
		if v ~= nil then
			local family = resolveFamily(v)
			if family ~= nil then
				if staleFamilies:has(family) then
					flag2 = true
				elseif updatedFamilies:has(family) then
					if tag == ClassComponent then
						flag2 = true
					else
						flag = true
					end
				end
			end
		end
		if
			failedBoundaries ~= nil
			and (failedBoundaries:has(current) or alternate ~= nil and failedBoundaries:has(alternate))
		then
			flag2 = true
		end

		if flag2 then
			current._debugNeedsRemount = true
		end
		if flag2 or flag then
			local ReactFiberWorkLoopnew = require(script.Parent["ReactFiberWorkLoop.new"])
			local scheduleUpdateOnFiber = ReactFiberWorkLoopnew.scheduleUpdateOnFiber
			scheduleUpdateOnFiber(current, SyncLane, NoTimestamp)
		end
		if child ~= nil and not flag2 then
			scheduleFibersWithFamiliesRecursively(child, updatedFamilies, staleFamilies)
		end
		if sibling ~= nil then
			scheduleFibersWithFamiliesRecursively(sibling, updatedFamilies, staleFamilies)
		end
	end
end

function New.findHostInstancesForRefresh(root, families)
	if __DEV__ then
		local hostInstances = WeakSet.new()
		local types = WeakSet.new(Array.map(families, function(family)
			return family.current
		end))
		findHostInstancesForMatchingFibersRecursively(root.current, types, hostInstances)
		return hostInstances
	end
	error(
		Error.new("Did not expect findHostInstancesForRefresh to be called in production.")
	)
end

function findHostInstancesForMatchingFibersRecursively(fiber, types, hostInstances)
	if __DEV__ then
		local child, sibling, tag, type_ = fiber.child, fiber.sibling, fiber.tag, fiber.type
		local candidateType

		if tag == FunctionComponent or tag == SimpleMemoComponent or tag == ClassComponent then
			candidateType = type_
		elseif tag == ForwardRef then
			candidateType = type_.render
		end

		local didMatch = false
		if candidateType ~= nil and types:has(candidateType) then
			didMatch = true
		end

		if didMatch then
			findHostInstancesForFiberShallowly(fiber, hostInstances)
		elseif child ~= nil then
			findHostInstancesForMatchingFibersRecursively(child, types, hostInstances)
		end

		if sibling ~= nil then
			findHostInstancesForMatchingFibersRecursively(sibling, types, hostInstances)
		end
	end
end

function findHostInstancesForFiberShallowly(fiber, hostInstances)
	if __DEV__ then
		local foundHostInstances = findChildHostInstancesForFiberShallowly(fiber, hostInstances)
		if foundHostInstances then
			return
		end

		local node = fiber
		while true do
			local condition_ = node.tag
			if condition_ == HostComponent then
				hostInstances:add(node.stateNode)
				return
			elseif condition_ == HostPortal then
				hostInstances:add(node.stateNode.containerInfo)
				return
			elseif condition_ == HostRoot then
				hostInstances:add(node.stateNode.containerInfo)
				return
			end
			if node.return_ == nil then
				error(Error.new("Expected to reach root first."))
			end
			node = node.return_
		end
	end
end

function findChildHostInstancesForFiberShallowly(fiber, hostInstances)
	if __DEV__ then
		local node = fiber
		local foundHostInstances = false
		while true do
			if node.tag == HostComponent then
				foundHostInstances = true
				hostInstances:add(node.stateNode)
			elseif node.child ~= nil then
				node.child.return_ = node
				node = node.child
				continue
			end
			if node == fiber then
				return foundHostInstances
			end
			while node.sibling == nil do
				if node.return_ == nil or node.return_ == fiber then
					return foundHostInstances
				end
				node = node.return_
			end

			assert(node.sibling ~= nil, "should be non-nil")
			node.sibling.return_ = node.return_
			node = node.sibling
		end
	end
	return false
end

return New