local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Immutable = require(parent.AppCommonLib).Immutable
local AddGameDetails = require(GameDetailRodux.GameDetails.AddGameDetails)
local SetGameDetailError = require(GameDetailRodux.GameDetails.SetGameDetailError)

return function(options, data)
	options = options or {}

	if data.type == SetGameDetailError.name then
		options = Immutable.Set(options, data.universeId, { errorType = data.errorType })
	elseif data.type == AddGameDetails.name then
		if not next(options) then
			return options
		end
		for k, _ in pairs(data.gameDetails) do
			if options[k] then
				options = Immutable.RemoveFromDictionary(options, k)
			end
		end
	end

	return options
end