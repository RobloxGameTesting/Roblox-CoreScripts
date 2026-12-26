local RoduxGames = script:FindFirstAncestor("RoduxGames")
local parent = RoduxGames.Parent
local Rodux = require(parent.Rodux)
local Dash = require(parent.Dash)
local PlayabilityStatus = require(RoduxGames.Enums.PlayabilityStatus)

local v = {}

return function(p)
	local networkingGames = p.networkingGames

	return Rodux.createReducer(v, {
		[networkingGames.GetExperiencesPlayabilityStatus.Succeeded.name] = function(p, p2)
			return Dash.reduce(p2.responseBody, function(p, value)
				local universeId = value.universeId
				local playabilityStatus = value.playabilityStatus

				return Dash.join(p, {
					[universeId] = PlayabilityStatus.fromRawValue(playabilityStatus),
				})
			end, p)
		end,
	})
end