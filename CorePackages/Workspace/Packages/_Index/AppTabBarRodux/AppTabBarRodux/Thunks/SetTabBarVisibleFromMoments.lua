local AppTabBarRodux = script:FindFirstAncestor("AppTabBarRodux")
local parent = AppTabBarRodux.Parent

local ArgCheck = require(parent.ArgCheck)
local SetTabBarVisible = require(AppTabBarRodux.Actions.SetTabBarVisible)

return function(tabBarVisible)
	ArgCheck.isType(tabBarVisible, "boolean", "SetTabBarVisibleFromMoments.isVisible")

	return function(object)
		if object:getState().TabBarVisible ~= tabBarVisible then
			object:dispatch(SetTabBarVisible(tabBarVisible))
		end
	end
end