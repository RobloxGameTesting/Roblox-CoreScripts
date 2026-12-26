local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_MENU_OPEN", function(isMenuOpen)
	return { isMenuOpen = isMenuOpen }
end)