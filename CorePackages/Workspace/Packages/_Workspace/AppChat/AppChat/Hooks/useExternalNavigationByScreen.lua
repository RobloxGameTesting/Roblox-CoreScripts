local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)

local useCallback = React.useCallback
local useReducer = React.useReducer
local Immutable = AppCommonLib.Immutable

local function externalNavigationByScreenReducer(p, p2)
	if p2.callback == nil then
		return Immutable.RemoveFromDictionary(p, p2.screen)
	end

	assert(p2.callback ~= nil, "")
	return Immutable.Set(p, p2.screen, p2.callback)
end

return function()
	local v, fn = useReducer(externalNavigationByScreenReducer, {})
	local callback = useCallback(function(callback, screen: string)
		fn({
			callback = callback,
			screen = screen,
		})
	end, { fn })

	return v, callback
end