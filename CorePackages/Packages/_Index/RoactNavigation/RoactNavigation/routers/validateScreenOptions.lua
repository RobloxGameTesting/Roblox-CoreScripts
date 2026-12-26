-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local invariant = require(script.Parent.Parent.utils.invariant)

return function(screenOptions, route)
	invariant(
		type(screenOptions.title) ~= "function",
		"title cannot be defined as a function in navigation options for screen '%s'",
		route.routeName
	)
end