local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_INSPECT_MENU_ENABLED", function(enabled)
	return { enabled = enabled }
end)