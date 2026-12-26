local RoduxGames = script:FindFirstAncestor("RoduxGames")
local parent = RoduxGames.Parent
local Rodux = require(parent.Rodux)
local Dash = require(parent.Dash)
local GameModel = require(RoduxGames.Models.GameModel)

local v = {}

return function(p)
	local networkingGames = p.networkingGames

	return Rodux.createReducer(v, {
		[networkingGames.GetExperiencesDetails.Succeeded.name] = function(p, p2)
			return Dash.reduce(p2.responseBody.data, function(p, value)
				local id = tostring(value.id)

				return Dash.join(p, { [id] = GameModel.format(value) })
			end, p)
		end,
	})
end