-- 7 of 7 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local console = require(Packages.Shared).console
local LuauPolyfill = require(Packages.LuauPolyfill)

local exports = {}

local function isCallable(value): boolean -- 3 equivalent calls inferred from this helper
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

local enableProfilerTimer = require(Packages.Shared).ReactFeatureFlags.enableProfilerTimer

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactTypes = require(Packages.Shared)

local DidCapture = require(script.Parent.ReactFiberFlags).DidCapture

local rendererID
local injectedHook
local hasLoggedError = false

function exports.isDevToolsPresent(): boolean
	return ReactGlobals.__REACT_DEVTOOLS_GLOBAL_HOOK__ ~= nil
end

function exports.injectInternals(internals): boolean
	if ReactGlobals.__REACT_DEVTOOLS_GLOBAL_HOOK__ == nil then
		return false
	end
	local hook = ReactGlobals.__REACT_DEVTOOLS_GLOBAL_HOOK__
	if hook.isDisabled then
		return true
	end

	if not hook.supportsFiber then
		if ReactGlobals.__DEV__ then
			console.error(
				"The installed version of React DevTools is too old and will not work with the current version of React. Please update React DevTools. https://reactjs.org/link/react-devtools"
			)
		end

		return true
	end
	local ok, err = pcall(function()
		rendererID = hook.inject(internals)

		injectedHook = hook
	end)

	if not ok and ReactGlobals.__DEV__ then
		console.error("React instrumentation encountered an error: %s.", err)
	end

	return true
end

function exports.onScheduleRoot(root, children)
	if ReactGlobals.__DEV__ and injectedHook and isCallable(injectedHook.onScheduleFiberRoot) then -- inferred equivalent call
		local ok, err = pcall(injectedHook.onScheduleFiberRoot, rendererID, root, children)

		if not ok and ReactGlobals.__DEV__ and not hasLoggedError then
			hasLoggedError = true
			console.error("React instrumentation encountered an error: %s", err)
		end
	end
end

function exports.onCommitRoot(root, priorityLevel)
	if injectedHook and isCallable(injectedHook.onCommitFiberRoot) then -- inferred equivalent call
		local ok, err = pcall(function()
			local didError = bit32.band(root.current.flags, DidCapture) == DidCapture
			if enableProfilerTimer then
				injectedHook.onCommitFiberRoot(rendererID, root, priorityLevel, didError)
			else
				injectedHook.onCommitFiberRoot(rendererID, root, nil, didError)
			end
		end)
		if not ok and ReactGlobals.__DEV__ and not hasLoggedError then
			hasLoggedError = true
			console.error("React instrumentation encountered an error: %s", err)
		end
	end
end

function exports.onCommitUnmount(fiber)
	if injectedHook and isCallable(injectedHook.onCommitFiberUnmount) then -- inferred equivalent call
		local ok, err = pcall(injectedHook.onCommitFiberUnmount, rendererID, fiber)
		if not ok and ReactGlobals.__DEV__ and not hasLoggedError then
			hasLoggedError = true
			console.error("React instrumentation encountered an error: %s", err)
		end
	end
end

return exports