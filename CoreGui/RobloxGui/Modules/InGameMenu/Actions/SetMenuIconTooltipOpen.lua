local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_MENU_ICON_TOOLTIP_OPEN", function(menuIconTooltipOpen)
	return { menuIconTooltipOpen = menuIconTooltipOpen }
end)