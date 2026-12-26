local RoduxGames = script:FindFirstAncestor("RoduxGames")
local parent = RoduxGames.Parent
local Rodux = require(parent.Rodux)
local Dash = require(parent.Dash)
local ProductModel = require(RoduxGames.Models.ProductModel)

local v = {}

return function(p)
	local networkingGames = p.networkingGames

	return Rodux.createReducer(v, {
		[networkingGames.GetExperiencesProductInfo.Succeeded.name] = function(p, p2)
			return Dash.reduce(p2.responseBody.data, function(p, value)
				local universeId = tostring(value.universeId)

				return Dash.join(p, { [universeId] = ProductModel.format(value) })
			end, p)
		end,
	})
end