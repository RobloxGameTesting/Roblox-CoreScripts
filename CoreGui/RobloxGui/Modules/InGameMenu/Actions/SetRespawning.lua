local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_RESPAWNING", function(respawning)
	return { respawning = respawning }
end)