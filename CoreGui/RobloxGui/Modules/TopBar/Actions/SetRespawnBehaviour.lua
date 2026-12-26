local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(respawnEnabled, customCallback)
	return {
		respawnEnabled = respawnEnabled,
		customCallback = customCallback,
	}
end)