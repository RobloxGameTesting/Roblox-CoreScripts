local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("CLOSE_REPORT_SENT_DIALOG", function()
	return {}
end)