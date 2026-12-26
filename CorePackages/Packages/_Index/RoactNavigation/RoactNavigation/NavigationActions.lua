-- 6 of 6 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local NavigationSymbol = require(script.Parent.NavigationSymbol)

local BACK_TOKEN = NavigationSymbol("BACK")
local INIT_TOKEN = NavigationSymbol("INIT")
local NAVIGATE_TOKEN = NavigationSymbol("NAVIGATE")
local SET_PARAMS_TOKEN = NavigationSymbol("SET_PARAMS")

local NavigationActions = {
	Back = BACK_TOKEN,
	Init = INIT_TOKEN,
	Navigate = NAVIGATE_TOKEN,
	SetParams = SET_PARAMS_TOKEN,
}

setmetatable(NavigationActions, {
	__index = function(_self, key)
		error(("%q is not a valid member of NavigationActions"):format(tostring(key)), 2)
	end,
})

function NavigationActions.back(payload)
	local data = payload or {}
	return {
		type = BACK_TOKEN,
		key = data.key,
		immediate = data.immediate,
	}
end

function NavigationActions.init(payload)
	local data = payload or {}
	return {
		type = INIT_TOKEN,
		params = data.params,
	}
end

function NavigationActions.navigate(payload)
	local data = payload or {}
	return {
		type = NAVIGATE_TOKEN,
		routeName = data.routeName,
		params = data.params,
		action = data.action,
		key = data.key,
	}
end

function NavigationActions.setParams(payload)
	local data = payload or {}
	return {
		type = SET_PARAMS_TOKEN,
		preserveFocus = true,
		key = data.key,
		params = data.params,
	}
end

return NavigationActions