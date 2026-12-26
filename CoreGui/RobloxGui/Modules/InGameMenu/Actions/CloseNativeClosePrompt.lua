local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("CLOSE_NATIVE_PROMPT", function()
	return {}
end)