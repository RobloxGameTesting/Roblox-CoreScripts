-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local createNavigator = require(script.Parent.createNavigator)
local StackRouter = require(root.routers.StackRouter)
local StackView = require(root.views.RobloxStackView.StackView)

return function(routeArray, stackConfig)
	local router = StackRouter(routeArray, stackConfig)

	return createNavigator(StackView, router, stackConfig or {})
end