-- 6 of 7 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)

local Shared = require(Package.Shared)
local console = Shared.console
local LuauPolyfill = require(Package.LuauPolyfill)
local inspect = LuauPolyfill.util.inspect

local Shared2 = require(Package.Shared)

local ReactSymbols = require(Package.Shared).ReactSymbols

local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE

function lazyInitializer(payload)
	if payload._status == -1 then
		local ctor = payload._result
		local thenable = ctor()

		payload._status = 0
		payload._result = thenable
		thenable:andThen(function(moduleObject)
			if payload._status == 0 then
				local defaultExport = moduleObject.default
				if ReactGlobals.__DEV__ and defaultExport == nil then
					console.error(
						"lazy: Expected the result of a dynamic import() call. Instead received: `%s`\n\nYour code should look like: \n  local MyComponent = lazy(function() return reqquire(script.Parent.MyComponent) end)",
						inspect(moduleObject)
					)
				end

				payload._status = 1
				payload._result = defaultExport
			end
		end, function(error_)
			if payload._status == 0 then
				payload._status = 2
				payload._result = error_
			end
		end)
	end
	if payload._status == 1 then
		return payload._result
	end
	error(payload._result)
end

local ReactLazy = {}

function ReactLazy.lazy(ctor)
	local lazyType = {
		["$$typeof"] = REACT_LAZY_TYPE,
		_payload = {
			_status = -1,

			_result = ctor,
		},

		_init = lazyInitializer,
	}

	if ReactGlobals.__DEV__ then
		local defaultProps
		local propTypes

		setmetatable(lazyType, {
			__index = function(self, key)
				if key == "defaultProps" then
					return defaultProps
				end
				if key == "propTypes" then
					return propTypes
				end
			end,

			__newindex = function(self, key, value)
				if key == "defaultProps" then
					console.error(
						"React.lazy(...): It is not supported to assign `defaultProps` to a lazy component import. Either specify them where the component is defined, or create a wrapping component around it."
					)

					defaultProps = value

					setmetatable(self, {
						__index = function() end,
						__newindex = function() end,
					})
				end
				if key == "propTypes" then
					console.error(
						"React.lazy(...): It is not supported to assign `propTypes` to a lazy component import. Either specify them where the component is defined, or create a wrapping component around it."
					)

					propTypes = value

					setmetatable(self, {
						__index = function() end,
						__newindex = function() end,
					})
				end
			end,
		})
	end

	return lazyType
end

return ReactLazy