local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(reportType, targetPlayer, sortedUserIds)
	return {
		reportType = reportType,
		targetPlayer = targetPlayer,
		sortedUserIds = sortedUserIds,
	}
end)