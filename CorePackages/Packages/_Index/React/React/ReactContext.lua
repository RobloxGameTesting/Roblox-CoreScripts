-- 3 of 4 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)

local Shared = require(Package.Shared)
local console = Shared.console

local ReactSymbols = require(Package.Shared).ReactSymbols
local REACT_PROVIDER_TYPE = ReactSymbols.REACT_PROVIDER_TYPE
local REACT_CONTEXT_TYPE = ReactSymbols.REACT_CONTEXT_TYPE

local ReactContext = {}

function ReactContext.createContext(defaultValue, calculateChangedBits)
	local context = {
		["$$typeof"] = REACT_CONTEXT_TYPE,
		_calculateChangedBits = calculateChangedBits,
		_currentValue = defaultValue,
		_currentValue2 = defaultValue,
		_threadCount = 0,

		Provider = nil,
		Consumer = nil,

		displayName = nil,

		_currentRenderer = nil,
		_currentRenderer2 = nil,
	}
	context.Provider = {
		["$$typeof"] = REACT_PROVIDER_TYPE,
		_context = context,
	}

	local hasWarnedAboutDisplayNameOnConsumer = false

	if ReactGlobals.__DEV__ then
		local Consumer = {
			["$$typeof"] = REACT_CONTEXT_TYPE,
			_context = context,
			_calculateChangedBits = context._calculateChangedBits,
		}

		setmetatable(Consumer, {
			__index = function(self, key)
				if key == "_currentValue" then
					return context._currentValue
				elseif key == "_currentValue2" then
					return context._currentValue2
				elseif key == "_threadCount" then
					return context._threadCount
				elseif key == "displayName" then
					return context.displayName
				end
				return nil
			end,
			__newindex = function(self, key, value)
				if key == "_currentValue" then
					context._currentValue = value
				elseif key == "_currentValue2" then
					context._currentValue2 = value
				elseif key == "_threadCount" then
					context._threadCount = value
				elseif key == "displayName" and not hasWarnedAboutDisplayNameOnConsumer then
					console.warn(
						"Setting `displayName` on Context.Consumer has no effect. "
							.. "You should set it directly on the context with Context.displayName = " .. value .. "."
					)
					hasWarnedAboutDisplayNameOnConsumer = true
				end
			end,
		})

		context.Consumer = Consumer
	else
		context.Consumer = context
	end

	if ReactGlobals.__DEV__ then
		context._currentRenderer = nil
		context._currentRenderer2 = nil
	end

	return context
end

return ReactContext