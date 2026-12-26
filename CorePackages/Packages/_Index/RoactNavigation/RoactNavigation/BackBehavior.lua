-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local NavigationSymbol = require(script.Parent.NavigationSymbol)

local NONE_TOKEN = NavigationSymbol("NONE")
local INITIAL_ROUTE_TOKEN = NavigationSymbol("INITIAL_ROUTE")
local ORDER_TOKEN = NavigationSymbol("ORDER")
local HISTORY_TOKEN = NavigationSymbol("HISTORY")

local BackBehavior = {
	None = NONE_TOKEN,
	InitialRoute = INITIAL_ROUTE_TOKEN,
	Order = ORDER_TOKEN,
	History = HISTORY_TOKEN,
}

setmetatable(BackBehavior, {
	__index = function(_self, key)
		error(("%q is not a valid member of BackBehavior"):format(tostring(key)), 2)
	end,
})

return BackBehavior