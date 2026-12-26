-- 8 of 8 functions are the same as in ReactRoblox 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent

local ReactRobloxHostTypes = require(script.Parent["ReactRobloxHostTypes.roblox"])

local ReactGlobals = require(Packages.ReactGlobals)
local ReconcilerTypes = require(Packages.ReactReconciler)

local ReactTypes = require(Packages.Shared)

local ReactInternalTypes = require(Packages.ReactReconciler)

local ReactRobloxComponentTree = require(script.Parent.ReactRobloxComponentTree)

local markContainerAsRoot = ReactRobloxComponentTree.markContainerAsRoot
local unmarkContainerAsRoot = ReactRobloxComponentTree.unmarkContainerAsRoot

local ReactFiberReconciler = require(script.Parent.Parent["ReactReconciler.roblox"])
local createContainer = ReactFiberReconciler.createContainer
local updateContainer = ReactFiberReconciler.updateContainer

local invariant = require(Packages.Shared).invariant

local enableEagerRootListeners = require(Packages.Shared).ReactFeatureFlags.enableEagerRootListeners

local flushSync = ReactFiberReconciler.flushSync
local flushPassiveEffects = ReactFiberReconciler.flushPassiveEffects

local BlockingRoot = ReactFiberReconciler.ReactRootTags.BlockingRoot
local ConcurrentRoot = ReactFiberReconciler.ReactRootTags.ConcurrentRoot
local LegacyRoot = ReactFiberReconciler.ReactRootTags.LegacyRoot

local createRootImpl

local ReactRobloxRoot = {}
ReactRobloxRoot.__index = ReactRobloxRoot

function ReactRobloxRoot.new(container, options)
	local root = setmetatable({}, ReactRobloxRoot)
	root._internalRoot = createRootImpl(container, ConcurrentRoot, options)

	return root
end

local function createBlockingRoot(container, tag, options) -- 2 equivalent calls inferred from this helper
	local root = setmetatable({}, ReactRobloxRoot)
	root._internalRoot = createRootImpl(container, tag, options)

	return root
end

function ReactRobloxRoot:render(children)
	local root = self._internalRoot

	updateContainer(children, root, nil)
end

function ReactRobloxRoot:unmount()
	local root = self._internalRoot
	local container = root.containerInfo

	flushSync(function()
		updateContainer(nil, root, nil, function()
			unmarkContainerAsRoot(container)
		end)
	end)

	flushPassiveEffects()
end

createRootImpl = function(container, tag, options)
	local hydrate = options ~= nil and options.hydrate == true
	local hydrationCallbacks = if options ~= nil then options.hydrationOptions else nil
	local mutableSources = options ~= nil
		and options.hydrationOptions ~= nil
		and options.hydrationOptions.mutableSources
		or nil

	local root = createContainer(container, tag, hydrate, hydrationCallbacks)
	markContainerAsRoot(root.current, container)

	return root
end

local exports = {}

local function isValidContainer(container): boolean -- 2 equivalent calls inferred from this helper
	return typeof(container) == "Instance"
end

exports.isValidContainer = isValidContainer

function exports.createRoot(container, options)
	invariant(
		isValidContainer(container), -- inferred equivalent call
		"createRoot(...): Target container is not a Roblox Instance."
	)
	warnIfReactDOMContainerInDEV(container)
	return ReactRobloxRoot.new(container, options)
end

function exports.createBlockingRoot(container, options)
	invariant(
		isValidContainer(container), -- inferred equivalent call
		"createRoot(...): Target container is not a Roblox Instance."
	)
	warnIfReactDOMContainerInDEV(container)
	return createBlockingRoot(container, BlockingRoot, options) -- inferred equivalent call
end

function exports.createLegacyRoot(container, options)
	return createBlockingRoot(container, LegacyRoot, options) -- inferred equivalent call
end

function warnIfReactDOMContainerInDEV(_)
	if ReactGlobals.__DEV__ then
	end
end

return exports