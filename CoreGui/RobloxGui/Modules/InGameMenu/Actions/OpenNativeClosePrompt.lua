local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("OPEN_NATIVE_CLOSE_PROMPT", function()
	return {}
end)