local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_MORE_MENU_OPEN", function(isMainPageMoreMenuOpen)
	return { isMainPageMoreMenuOpen = isMainPageMoreMenuOpen }
end)