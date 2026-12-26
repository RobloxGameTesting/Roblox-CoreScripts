-- 3 of 3 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent

local ReactTypes = require(Packages.Shared)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactWorkTags = require(script.Parent.ReactWorkTags)
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local SuspenseListComponent = ReactWorkTags.SuspenseListComponent
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local NoFlags = ReactFiberFlags.NoFlags
local DidCapture = ReactFiberFlags.DidCapture
local isSuspenseInstancePending = ReactFiberHostConfig.isSuspenseInstancePending
local isSuspenseInstanceFallback = ReactFiberHostConfig.isSuspenseInstanceFallback

local exports = {}

function exports.shouldCaptureSuspense(workInProgress, hasInvisibleParent: boolean): boolean
	local nextState = workInProgress.memoizedState
	if nextState then
		return nextState.dehydrated ~= nil
	end

	local props = workInProgress.memoizedProps

	if props.fallback == nil then
		return false
	end

	if props.unstable_avoidThisFallback ~= true then
		return true
	end

	return not hasInvisibleParent
end

function exports.findFirstSuspended(row)
	local node = row
	while node ~= nil do
		if node.tag == SuspenseComponent then
			local state = node.memoizedState
			if state then
				local dehydrated = state.dehydrated
				if
					dehydrated == nil
					or isSuspenseInstancePending(dehydrated)
					or isSuspenseInstanceFallback(dehydrated)
				then
					return node
				end
			end
		elseif node.tag == SuspenseListComponent and node.memoizedProps.revealOrder ~= nil then
			if bit32.band(node.flags, DidCapture) ~= NoFlags then
				return node
			end
		elseif node.child ~= nil then
			node.child.return_ = node
			node = node.child
			continue
		end
		if node == row then
			return nil
		end
		while node.sibling == nil do
			if node.return_ == nil or node.return_ == row then
				return nil
			end

			node = node.return_
		end

		node.sibling.return_ = node.return_
		node = node.sibling
	end
	return nil
end

return exports