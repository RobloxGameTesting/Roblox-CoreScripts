local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(reportType, targetPlayer)
	return {
		reportType = reportType,
		targetPlayer = targetPlayer,
	}
end)