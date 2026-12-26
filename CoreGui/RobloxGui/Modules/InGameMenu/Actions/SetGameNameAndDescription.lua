local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(gameName, gameDescription)
	return {
		gameName = gameName,
		gameDescription = gameDescription,
	}
end)