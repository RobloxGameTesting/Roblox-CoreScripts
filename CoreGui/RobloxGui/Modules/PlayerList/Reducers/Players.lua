local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local Actions = script.Parent.Parent.Actions
local AddPlayer = require(Actions.AddPlayer)
local RemovePlayer = require(Actions.RemovePlayer)

local reducer = Rodux.createReducer({}, {
	[AddPlayer.name] = function(p, p2)
		return Cryo.List.join(p, { p2.player })
	end,

	[RemovePlayer.name] = function(p, p2)
		return Cryo.List.filter(p, function(player)
			return player ~= p2.player
		end)
	end,
})

return reducer