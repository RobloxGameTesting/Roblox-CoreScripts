-- 13 of 14 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array

local console = require(Package.Shared).console

local Shared = require(Package.Shared)

local Shared2 = require(Package.Shared)

local ReactCurrentDispatcher = require(Package.Shared).ReactSharedInternals.ReactCurrentDispatcher

local function resolveDispatcher() -- 13 equivalent calls inferred from this helper
	local dispatcher = ReactCurrentDispatcher.current

	if ReactGlobals.__DEV__ and dispatcher == nil then
		console.error(
			[[
Invalid hook call. Hooks can only be called inside of the body of a function component. This could happen for one of the following reasons:
1. You might have mismatching versions of React and the renderer (such as React DOM)
2. You might be breaking the Rules of Hooks
3. You might have more than one copy of React in the same app
See https://reactjs.org/link/invalid-hook-call for tips about how to debug and fix this problem.]]
		)
	end

	return dispatcher
end

local ReactHooks = {}

function ReactHooks.useContext(Context, unstable_observedBits, ...)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	if ReactGlobals.__DEV__ then
		if unstable_observedBits ~= nil then
			console.error(
				"useContext() second argument is reserved for future use in React. Passing it is not supported. You passed: %s.%s",
				unstable_observedBits,
				typeof(unstable_observedBits) == "number"
					and Array.isArray({ ... })
					and "\n\nDid you call Array.map(useContext)? Calling Hooks inside a loop is not supported. Learn more at https://reactjs.org/link/rules-of-hooks"
					or ""
			)
		end

		if Context._context ~= nil then
			local realContext = Context._context

			if realContext.Consumer == Context then
				console.error(
					"Calling useContext(Context.Consumer) is not supported, may cause bugs, and will be removed in a future major release. Did you mean to call useContext(Context) instead?"
				)
			elseif realContext.Provider == Context then
				console.error(
					"Calling useContext(Context.Provider) is not supported. Did you mean to call useContext(Context) instead?"
				)
			end
		end
	end

	return dispatcher.useContext(Context, unstable_observedBits)
end

function ReactHooks.useState(initialState, ...)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useState(initialState, ...)
end

function ReactHooks.useReducer(reducer, initialArg, init)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useReducer(reducer, initialArg, init)
end

function ReactHooks.useRef(initialValue)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useRef(initialValue)
end

function ReactHooks.useBinding(initialValue)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useBinding(initialValue)
end

function ReactHooks.useEffect(create, deps)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useEffect(create, deps)
end

function ReactHooks.useLayoutEffect(create, deps)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useLayoutEffect(create, deps)
end

function ReactHooks.useCallback(callback, deps)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useCallback(callback, deps)
end

function ReactHooks.useMemo(create, deps)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useMemo(create, deps)
end

function ReactHooks.useImperativeHandle(ref, create, deps)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useImperativeHandle(ref, create, deps)
end

function ReactHooks.useDebugValue(value, formatterFn)
	if ReactGlobals.__DEV__ then
		local dispatcher = resolveDispatcher() -- inferred equivalent call
		return dispatcher.useDebugValue(value, formatterFn)
	end

	return nil
end

ReactHooks.emptyObject = {}

function ReactHooks.useOpaqueIdentifier()
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useOpaqueIdentifier()
end

function ReactHooks.useMutableSource(source, getSnapshot, subscribe)
	local dispatcher = resolveDispatcher() -- inferred equivalent call
	return dispatcher.useMutableSource(source, getSnapshot, subscribe)
end

return ReactHooks