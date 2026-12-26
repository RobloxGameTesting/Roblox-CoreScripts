local Package = script.Parent.Parent.Parent

local ReactGlobals = require(Package.ReactGlobals)
local Shared = require(Package.Shared)

local ReactRobloxHostTypesroblox = require(script.Parent["ReactRobloxHostTypes.roblox"])

local ReactRobloxRoot = require(script.Parent.ReactRobloxRoot)
local createRoot = ReactRobloxRoot.createRoot
local createBlockingRoot = ReactRobloxRoot.createBlockingRoot
local createLegacyRoot = ReactRobloxRoot.createLegacyRoot
local isValidContainer = ReactRobloxRoot.isValidContainer

local ReactReconcilerroblox = require(script.Parent.Parent["ReactReconciler.roblox"])

local batchedUpdates = ReactReconcilerroblox.batchedUpdates

local flushSync = ReactReconcilerroblox.flushSync

local injectIntoDevTools = ReactReconcilerroblox.injectIntoDevTools
local flushPassiveEffects = ReactReconcilerroblox.flushPassiveEffects
local IsThisRendererActing = ReactReconcilerroblox.IsThisRendererActing

local createPortal2 = ReactReconcilerroblox.createPortal

local ReactVersion = require(Package.Shared).ReactVersion
local invariant = require(Package.Shared).invariant
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local enableNewReconciler = ReactFeatureFlags.enableNewReconciler

local ReactRobloxComponentTree = require(script.Parent.ReactRobloxComponentTree)
local getInstanceFromNode = ReactRobloxComponentTree.getInstanceFromNode
local getNodeFromInstance = ReactRobloxComponentTree.getNodeFromInstance
local getFiberCurrentPropsFromNode = ReactRobloxComponentTree.getFiberCurrentPropsFromNode
local getClosestInstanceFromNode = ReactRobloxComponentTree.getClosestInstanceFromNode

local Event = require(Package.Shared).Event
local Change = require(Package.Shared).Change
local Tag = require(Package.Shared).Tag

local function createPortal(p, p2, p3: string?)
	invariant(
		isValidContainer(p2),
		"Target container is not a Roblox Instance."
	)

	return createPortal2(p, p2, nil, p3)
end

local ReactRoblox = {
	createPortal = createPortal,
	unstable_batchedUpdates = batchedUpdates,
	flushSync = flushSync,
	__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = {
		Events = {
			getInstanceFromNode = getInstanceFromNode,
			getNodeFromInstance = getNodeFromInstance,
			getFiberCurrentPropsFromNode = getFiberCurrentPropsFromNode,
			flushPassiveEffects = flushPassiveEffects,
			IsThisRendererActing = IsThisRendererActing,
		},
	},

	version = ReactVersion,
	createRoot = createRoot,
	createBlockingRoot = createBlockingRoot,
	createLegacyRoot = createLegacyRoot,
	Event = Event,
	Change = Change,
	Tag = Tag,
	unstable_isNewReconciler = enableNewReconciler,
	act = function(_)
		error(
			"ReactRoblox.act is only available in testing environments, not production. Enable the `__ROACT_17_MOCK_SCHEDULER__` global in your test configuration in order to use `act`."
		)
	end,
}

if ReactGlobals.__ROACT_17_MOCK_SCHEDULER__ then
	ReactRoblox.act = ReactReconcilerroblox.act
end

injectIntoDevTools({
	findFiberByHostInstance = getClosestInstanceFromNode,
	bundleType = if ReactGlobals.__DEV__ then 1 else 0,
	version = ReactVersion,
	rendererPackageName = "ReactRoblox",
})

if ReactGlobals.__DEV__ then
end

ReactRoblox.robloxReactProfiling = ReactReconcilerroblox.robloxReactProfiling
ReactRoblox.schedulingProfiler = ReactReconcilerroblox.schedulingProfiler

return ReactRoblox