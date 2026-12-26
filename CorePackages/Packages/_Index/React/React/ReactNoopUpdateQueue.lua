-- 2 of 2 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local console = require(Packages.Shared).console

local didWarnStateUpdateForUnmountedComponent = {}

local function warnNoop(publicInstance, callerName: string) -- 3 equivalent calls inferred from this helper
	if ReactGlobals.__DEV__ then
		local componentName = publicInstance.__componentName or "ReactClass"
		local warningKey = componentName .. "." .. callerName
		if didWarnStateUpdateForUnmountedComponent[warningKey] then
			return
		end

		console.error(
			"Can't call %s on a component that is not yet mounted. This is a no-op, but it might indicate a bug in your application. Instead, assign to `self.state` directly with the desired state in the %s component's `init` method.",
			callerName,
			componentName
		)
		didWarnStateUpdateForUnmountedComponent[warningKey] = true
	end
end

local ReactNoopUpdateQueue = {}

function ReactNoopUpdateQueue.isMounted(_): boolean
	return false
end

function ReactNoopUpdateQueue.enqueueForceUpdate(publicInstance, _, _)
	warnNoop(publicInstance, "forceUpdate") -- inferred equivalent call
end

function ReactNoopUpdateQueue.enqueueReplaceState(publicInstance, _, _, _)
	warnNoop(publicInstance, "replaceState") -- inferred equivalent call
end

function ReactNoopUpdateQueue.enqueueSetState(publicInstance, _, _, _)
	warnNoop(publicInstance, "setState") -- inferred equivalent call
end

return ReactNoopUpdateQueue