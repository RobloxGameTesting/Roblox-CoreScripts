local AppTabBarRodux = script:FindFirstAncestor("AppTabBarRodux")
local parent = AppTabBarRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(isVisible)
	return { isVisible = isVisible }
end)