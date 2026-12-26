local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local GetUserSettingsAndOptions = require(GameDetailRodux.GameDetails.GetUserSettingsAndOptions)

local parent = GameDetailRodux.Parent
local Promise = require(parent.Promise)

return function(p)
	return GetUserSettingsAndOptions(p):andThen(function(p)
		local responseBody = p.responseBody

		if not responseBody then
			Promise.reject("Unexpected response when fetching user settings and options")
		end

		return Promise.resolve(responseBody)
	end, function(err)
		return Promise.reject(err)
	end)
end