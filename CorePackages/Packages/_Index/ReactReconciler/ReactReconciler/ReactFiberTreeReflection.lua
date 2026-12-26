-- 10 of 11 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)

local console = require(Package.Shared).console

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactFiberSuspenseComponentnew = require(script.Parent["ReactFiberSuspenseComponent.new"])

local invariant = require(Package.Shared).invariant

local getInstance = require(Package.Shared).ReactInstanceMap.get
local ReactSharedInternals = require(Package.Shared).ReactSharedInternals
local getComponentName = require(Package.Shared).getComponentName
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local ClassComponent = ReactWorkTags.ClassComponent
local HostComponent = ReactWorkTags.HostComponent
local HostRoot = ReactWorkTags.HostRoot
local HostPortal = ReactWorkTags.HostPortal
local HostText = ReactWorkTags.HostText
local FundamentalComponent = ReactWorkTags.FundamentalComponent
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local NoFlags = ReactFiberFlags.NoFlags
local Placement = ReactFiberFlags.Placement
local Hydrating = ReactFiberFlags.Hydrating

local enableFundamentalAPI = require(Package.Shared).ReactFeatureFlags.enableFundamentalAPI

local ReactCurrentOwner = ReactSharedInternals.ReactCurrentOwner

local ReactFiberTreeReflection = {}

local function getNearestMountedFiber(fiber)
	local node = fiber

	local nearestMounted = fiber
	if fiber.alternate then
		while node.return_ do
			node = node.return_
		end
	else
		local nextNode = node
		repeat
			node = nextNode
			if bit32.band(node.flags, bit32.bor(Placement, Hydrating)) ~= NoFlags then
				nearestMounted = node.return_
			end

			nextNode = node.return_
		until not nextNode
	end

	if node.tag == HostRoot then
		return nearestMounted
	end

	return nil
end
ReactFiberTreeReflection.getNearestMountedFiber = getNearestMountedFiber

function ReactFiberTreeReflection.getSuspenseInstanceFromFiber(fiber)
	if fiber.tag == SuspenseComponent then
		local suspenseState = fiber.memoizedState
		if suspenseState == nil then
			local current = fiber.alternate
			if current ~= nil then
				suspenseState = current.memoizedState
			end
		end
		if suspenseState then
			return suspenseState.dehydrated
		end
	end
	return nil
end

function ReactFiberTreeReflection.getContainerFromFiber(fiber)
	return if fiber.tag == HostRoot then fiber.stateNode.containerInfo else nil
end

function ReactFiberTreeReflection.isFiberMounted(fiber): boolean
	return getNearestMountedFiber(fiber) == fiber
end

function ReactFiberTreeReflection.isMounted(component): boolean
	if ReactGlobals.__DEV__ then
		local owner = ReactCurrentOwner.current
		if owner ~= nil and owner.tag == ClassComponent then
			local instance = owner.stateNode
			if not instance._warnedAboutRefsInRender then
				console.error(
					"%s is accessing isMounted inside its render() function. render() should be a pure function of props and state. It should never access something that requires stale data from the previous render, such as refs. Move this logic to componentDidMount and componentDidUpdate instead.",
					getComponentName(owner.type) or "A component"
				)
			end
			instance._warnedAboutRefsInRender = true
		end
	end

	local fiber = getInstance(component)
	if not fiber then
		return false
	end

	return getNearestMountedFiber(fiber) == fiber
end

local function assertIsMounted(fiber) -- 2 equivalent calls inferred from this helper
	invariant(
		getNearestMountedFiber(fiber) == fiber,
		"Unable to find node on an unmounted component."
	)
end

local function findCurrentFiberUsingSlowPath(fiber)
	local alternate = fiber.alternate
	if not alternate then
		local nearestMounted = getNearestMountedFiber(fiber)
		invariant(nearestMounted ~= nil, "Unable to find node on an unmounted component.")
		if nearestMounted ~= fiber then
			return nil
		end
		return fiber
	end

	local current = fiber
	local alternate2 = alternate
	while true do
		local parentA = current.return_
		if parentA == nil then
			break
		end

		local parentB = parentA.alternate
		if parentB == nil then
			local nextParent = parentA.return_
			if nextParent == nil then
				break
			end
			current = nextParent
			alternate2 = nextParent
		else
			if parentA.child == parentB.child then
				local child = parentA.child
				while child do
					if child == current then
						assertIsMounted(parentA) -- inferred equivalent call

						return fiber
					end
					if child == alternate2 then
						assertIsMounted(parentA) -- inferred equivalent call

						return alternate
					end
					child = child.sibling
				end

				invariant(false, "Unable to find node on an unmounted component.")
			end

			if current.return_ ~= alternate2.return_ then
				current = parentA
				alternate2 = parentB
			else
				local didFindChild = false
				local child = parentA.child
				while child do
					if child == current then
						didFindChild = true
						current = parentA
						alternate2 = parentB
						break
					elseif child == alternate2 then
						didFindChild = true
						alternate2 = parentA
						current = parentB
						break
					end
					child = child.sibling
				end
				if not didFindChild then
					local child = parentB.child
					while child do
						if child == current then
							didFindChild = true
							current = parentB
							alternate2 = parentA
							break
						elseif child == alternate2 then
							didFindChild = true
							alternate2 = parentB
							current = parentA
							break
						end
						child = child.sibling
					end
					invariant(
						didFindChild,
						"Child was not found in either parent set. This indicates a bug in React related to the return pointer. Please file an issue."
					)
				end
			end

			invariant(
				current.alternate == alternate2,
				"Return fibers should always be each others' alternates. This error is likely caused by a bug in React. Please file an issue."
			)
		end
	end

	invariant(current.tag == HostRoot, "Unable to find node on an unmounted component.")
	if current.stateNode.current == current then
		return fiber
	end

	return alternate
end
ReactFiberTreeReflection.findCurrentFiberUsingSlowPath = findCurrentFiberUsingSlowPath

function ReactFiberTreeReflection.findCurrentHostFiber(parent)
	local currentParent = findCurrentFiberUsingSlowPath(parent)
	if not currentParent then
		return nil
	end

	local node = currentParent
	while true do
		local child = node.child
		if node.tag == HostComponent or node.tag == HostText then
			return node
		elseif child then
			child.return_ = node
			node = child
		else
			if node == currentParent then
				return nil
			end
			local return_ = node.return_
			local sibling = node.sibling
			while not sibling do
				if not return_ or return_ == currentParent then
					return nil
				end
			end

			sibling.return_ = return_
			node = sibling
		end
	end
end

function ReactFiberTreeReflection.findCurrentHostFiberWithNoPortals(parent)
	local currentParent = findCurrentFiberUsingSlowPath(parent)
	if not currentParent then
		return nil
	end

	local node = currentParent
	while true do
		local child = node.child

		if
			node.tag == HostComponent
			or node.tag == HostText
			or enableFundamentalAPI and node.tag == FundamentalComponent
		then
			return node
		elseif child and node.tag ~= HostPortal then
			child.return_ = node
			node = child
		else
			if node == currentParent then
				return nil
			end
			local return_ = node.return_
			local sibling = node.sibling
			while not sibling do
				if not return_ or return_ == currentParent then
					return nil
				end
			end

			sibling.return_ = return_
			node = sibling
		end
	end
end

function ReactFiberTreeReflection.isFiberSuspenseAndTimedOut(fiber): boolean
	local memoizedState = fiber.memoizedState
	return fiber.tag == SuspenseComponent and memoizedState ~= nil and memoizedState.dehydrated == nil
end

function ReactFiberTreeReflection.doesFiberContain(parentFiber, childFiber): boolean
	local node = childFiber
	local parentFiberAlternate = parentFiber.alternate
	while node ~= nil do
		if node == parentFiber or node == parentFiberAlternate then
			return true
		end

		node = node.return_
	end
	return false
end

return ReactFiberTreeReflection