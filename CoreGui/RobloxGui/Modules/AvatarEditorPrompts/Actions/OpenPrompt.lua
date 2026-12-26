local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(promptType, promptInfo)
	return {
		promptType = promptType,
		promptInfo = promptInfo,
	}
end)