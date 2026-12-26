-- 5 of 5 functions are the same as in ReactRoblox 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent

local ReactRobloxHostTypes = require(script.Parent["ReactRobloxHostTypes.roblox"])

local ReactInternalTypes = require(Packages.ReactReconciler)

local Shared = require(Packages.Shared)

local ReactWorkTags
local HostComponent
local HostText
local HostRoot
local SuspenseComponent

local getParentSuspenseInstance
local invariant = Shared.invariant

local exports = {}

local containerToRoot = {}

local instanceToFiber = {}
local instanceToProps = {}

local randomKey = string.sub(tostring(math.random()), 3)
local internalInstanceKey = "__reactFiber$" .. randomKey
local internalContainerInstanceKey = "__reactContainer$" .. randomKey

function exports.precacheFiberNode(p, key)
	instanceToFiber[key] = p
end

function exports.uncacheFiberNode(node)
	instanceToFiber[node] = nil
	instanceToProps[node] = nil
end

function exports.markContainerAsRoot(root, key)
	containerToRoot[key] = root
end

function exports.unmarkContainerAsRoot(key)
	containerToRoot[key] = nil
end

function exports.isContainerMarkedAsRoot(key): boolean
	return not not containerToRoot[key]
end

function exports.getClosestInstanceFromNode(targetNode)
	local targetInst = instanceToFiber[targetNode]
	if targetInst then
		return targetInst
	end

	local parentNode = targetNode.Parent

	while parentNode do
		local targetInst = instanceToFiber[parentNode]
		if targetInst then
			local alternate = targetInst.alternate

			if targetInst.child ~= nil or alternate ~= nil and alternate.child ~= nil then
				if getParentSuspenseInstance == nil then
					getParentSuspenseInstance = require(script.Parent.ReactRobloxHostConfig).getParentSuspenseInstance
				end

				local suspenseInstance = getParentSuspenseInstance(targetNode)
				while suspenseInstance ~= nil do
					local targetSuspenseInst = instanceToFiber[suspenseInstance]
					if targetSuspenseInst then
						return targetSuspenseInst
					end

					suspenseInstance = getParentSuspenseInstance(suspenseInstance)
				end
			end

			return targetInst
		end
		targetNode = parentNode
		parentNode = targetNode.Parent
	end
	return nil
end

function exports.getInstanceFromNode(node)
	if ReactWorkTags == nil then
		local ReactReconciler = require(script.Parent.Parent["ReactReconciler.roblox"])
		ReactWorkTags = ReactReconciler.ReactWorkTags

		HostComponent = ReactWorkTags.HostComponent
		if Shared.ReactFeatureFlags.fixGetInstanceFromNode then
			HostText = ReactWorkTags.HostText
			HostRoot = ReactWorkTags.HostRoot
			SuspenseComponent = ReactWorkTags.SuspenseComponent
		else
			HostText = ReactWorkTags.HostComponent
			HostRoot = ReactWorkTags.HostComponent
			SuspenseComponent = ReactWorkTags.HostComponent
		end
	end

	local inst
	if Shared.ReactFeatureFlags.fixGetInstanceFromNode then
		inst = instanceToFiber[node] or containerToRoot[node]
	else
		inst = node[internalInstanceKey] or node[internalContainerInstanceKey]
	end

	if inst then
		if
			inst.tag == HostComponent
			or inst.tag == HostText
			or inst.tag == SuspenseComponent
			or inst.tag == HostRoot
		then
			return inst
		end
		return nil
	end

	return nil
end

function exports.getNodeFromInstance(inst)
	if inst.tag == HostComponent or inst.tag == HostText then
		return inst.stateNode
	end

	invariant(false, "getNodeFromInstance: Invalid argument.")

	error("getNodeFromInstance: Invalid argument.")
end

function exports.getFiberCurrentPropsFromNode(key)
	return instanceToProps[key]
end

function exports.updateFiberProps(key, instanceToProp)
	instanceToProps[key] = instanceToProp
end

return exports