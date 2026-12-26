local RoduxGames = script:FindFirstAncestor("RoduxGames")
local parent = RoduxGames.Parent
local Rodux = require(parent.Rodux)
local Dash = require(parent.Dash)
local GameMediaModel = require(RoduxGames.Models.GameMediaModel)

local v = {}

return function(p)
	local networkingGames = p.networkingGames
	return Rodux.createReducer(v, {
		[networkingGames.GetExperienceMedia.Succeeded.name] = function(p, p2)
			local id = tostring(p2.ids[1])
			return Dash.join(p, {
				[id] = Dash.map(p2.responseBody.data, function(p)
					return GameMediaModel.format(p)
				end),
			})
		end,
	})
end