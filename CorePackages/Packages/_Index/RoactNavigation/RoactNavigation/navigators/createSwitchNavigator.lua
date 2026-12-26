-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local createNavigator = require(script.Parent.createNavigator)
local SwitchRouter = require(root.routers.SwitchRouter)
local SwitchView = require(root.views.SwitchView.SwitchView)

return function(routeArray, switchConfig)
	if switchConfig == nil then
		switchConfig = {}
	end
	local router = SwitchRouter(routeArray, switchConfig)

	return createNavigator(SwitchView, router, switchConfig)
end