local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(reportType, targetPlayer, onGoBack)
	return {
		reportType = reportType,
		targetPlayer = targetPlayer,
		onGoBack = onGoBack,
	}
end)