local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(numberEmotesLoaded)
	return { numberEmotesLoaded = numberEmotesLoaded }
end)