local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(reportType, targetPlayer, reportCategory)
	return {
		reportType = reportType,
		targetPlayer = targetPlayer,
		reportCategory = reportCategory,
	}
end)