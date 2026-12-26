-- 6 of 7 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)

local __DEV__ = ReactGlobals.__DEV__

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactSharedInternals = require(Package.Shared).ReactSharedInternals
local ReactFiberComponentStack = require(script.Parent.ReactFiberComponentStack)
local getStackByFiberInDevAndProd = ReactFiberComponentStack.getStackByFiberInDevAndProd
local getComponentName = require(Package.Shared).getComponentName

local ReactDebugCurrentFrame = ReactSharedInternals.ReactDebugCurrentFrame

local exports = {
	current = nil,
	isRendering = false,
}

function exports.getCurrentFiberOwnerNameInDevOrNull()
	if __DEV__ then
		if exports.current == nil then
			return nil
		end

		local owner = exports.current._debugOwner
		if owner then
			return getComponentName(owner.type)
		end
	end
	return nil
end

local function getCurrentFiberStackInDev()
	if __DEV__ then
		if exports.current == nil then
			return ""
		end

		return getStackByFiberInDevAndProd(exports.current)
	end
	return ""
end

function exports.resetCurrentFiber()
	if __DEV__ then
		ReactDebugCurrentFrame.getCurrentStack = nil
		exports.current = nil
		exports.isRendering = false
	end
end

function exports.setCurrentFiber(fiber)
	if __DEV__ then
		ReactDebugCurrentFrame.getCurrentStack = getCurrentFiberStackInDev
		exports.current = fiber
		exports.isRendering = false
	end
end

function exports.setIsRendering(rendering: boolean)
	if __DEV__ then
		exports.isRendering = rendering
	end
end

function exports.getIsRendering()
	if __DEV__ then
		return exports.isRendering
	end
	return false
end

return exports