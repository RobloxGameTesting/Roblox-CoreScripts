-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local invariant = require(script.Parent.utils.invariant)

return function(router, routeName)
	if router.childRouters and router.childRouters[routeName] then
		return router.childRouters[routeName]
	end

	invariant(
		type(router.getComponentForRouteName) == "function",
		"router.getComponentForRouteName must be a function if no child routers are specified"
	)
	local component = router.getComponentForRouteName(routeName)

	if type(component) == "table" then
		return component.router
	end
	return nil
end