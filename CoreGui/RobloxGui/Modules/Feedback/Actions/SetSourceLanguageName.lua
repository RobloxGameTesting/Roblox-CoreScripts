local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(sourceLanguageName)
	return { sourceLanguageName = sourceLanguageName }
end)