-- 3 of 3 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local console = require(script.Parent.console)

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local UninitializedState = {}

setmetatable(UninitializedState, {
	__index = function(table, key)
		if ReactGlobals.__DEV__ then
			console.warn(
				"Attempted to access uninitialized state. Use setState to initialize state"
			)
		end
		return nil
	end,
	__newindex = function(table, key)
		if ReactGlobals.__DEV__ then
			console.error(
				"Attempted to directly mutate state. Use setState to assign new values to state."
			)
		end
		return nil
	end,
	__tostring = function(self): string
		return "<uninitialized component state>"
	end,
	__metatable = "UninitializedState",
})

return UninitializedState