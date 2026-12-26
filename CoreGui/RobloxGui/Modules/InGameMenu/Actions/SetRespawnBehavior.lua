local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_RESPAWN_BEHAVIOR", function(respawnEnabled, customCallback)
	return {
		respawnEnabled = respawnEnabled,
		customCallback = customCallback,
	}
end)