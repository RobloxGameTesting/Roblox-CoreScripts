local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local Actions = script.Parent.Parent.Actions
local AddPlayer = require(Actions.AddPlayer)
local RemovePlayer = require(Actions.RemovePlayer)
local SetPlayerLeaderstat = require(Actions.SetPlayerLeaderstat)

local reducer = Rodux.createReducer({}, {
	[AddPlayer.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { [p2.userId] = {} })
	end,

	[RemovePlayer.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { [p2.userId] = Cryo.None })
	end,

	[SetPlayerLeaderstat.name] = function(byUserId, data)
		if byUserId[data.userId] == nil then
			return byUserId
		end
		return Cryo.Dictionary.join(byUserId, {
			[data.userId] = Cryo.Dictionary.join(byUserId[data.userId], {
				[data.leaderstat] = data.value,
			}),
		})
	end,
})

return reducer