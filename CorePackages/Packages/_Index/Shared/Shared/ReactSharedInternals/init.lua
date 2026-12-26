local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local console = require(Package.LuauPolyfill).console
local function onlyInTestError(message: string)
	return function()
		console.error(message .. " is only available in tests, not in production")
	end
end

local ReactCurrentDispatcher = require(script.ReactCurrentDispatcher)

local ReactCurrentBatchConfig = require(script.ReactCurrentBatchConfig)
local ReactCurrentOwner = require(script.ReactCurrentOwner)
local ReactDebugCurrentFrame = require(script.ReactDebugCurrentFrame)
local IsSomeRendererActing = require(script.IsSomeRendererActing)

return {
	ReactCurrentDispatcher = ReactCurrentDispatcher,
	ReactCurrentBatchConfig = ReactCurrentBatchConfig,
	ReactCurrentOwner = ReactCurrentOwner,
	IsSomeRendererActing = IsSomeRendererActing,
	ReactDebugCurrentFrame = if ReactGlobals.__DEV__
		then ReactDebugCurrentFrame
		else {
			setExtraStackFrame = function(_: string?) end,
		},
}