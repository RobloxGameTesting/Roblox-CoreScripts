local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local ArgCheck = require(parent.ArgCheck)
local AppCommonLib = require(parent.AppCommonLib)
local Symbol = AppCommonLib.Symbol

local RNAdapterThunk = {}
local RNAdapterThunkTag = Symbol.named("RNAdapterThunkTag")

function RNAdapterThunk.middleware(p)
	ArgCheck.isType(p, "function", "rnDispatcher")

	return function(callback, p2)
		return function(callback2)
			if typeof(callback2) == "table" and callback2[RNAdapterThunkTag] == true then
				return callback2(p2, p)
			end
			return callback(callback2)
		end
	end
end

function RNAdapterThunk.new(kind, callback)
	ArgCheck.isNonEmptyString(kind, "name")
	ArgCheck.isType(callback, "function", "onInvoke")

	return setmetatable({
		[RNAdapterThunkTag] = true,
		type = kind,
	}, {
		__call = function(self, ...)
			callback(...)
		end,
	})
end

function RNAdapterThunk.test(callback, p, p2)
	ArgCheck.assert(
		type(callback) == "table" and callback[RNAdapterThunkTag] == true,
		"'thunk' must be a valid RNAdapterThunk"
	)

	return callback(p, p2)
end

function RNAdapterThunk.is(value): boolean
	if type(value) == "table" then
		return value[RNAdapterThunkTag] == true
	end

	return false
end

return RNAdapterThunk