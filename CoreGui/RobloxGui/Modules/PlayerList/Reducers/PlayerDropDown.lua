local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local Actions = script.Parent.Parent.Actions
local OpenPlayerDropDown = require(Actions.OpenPlayerDropDown)
local ClosePlayerDropDown = require(Actions.ClosePlayerDropDown)
local RemovePlayer = require(Actions.RemovePlayer)
local SetPlayerListVisibility = require(Actions.SetPlayerListVisibility)

local v = {
	isVisible = false,
	selectedPlayer = nil,
}

local reducer = Rodux.createReducer(v, {
	[SetPlayerListVisibility.name] = function(p, p2)
		if not p2.isVisible then
			return {
				isVisible = false,
				selectedPlayer = nil,
			}
		end
		return p
	end,

	[OpenPlayerDropDown.name] = function(_, p)
		return {
			isVisible = true,
			selectedPlayer = p.selectedPlayer,
		}
	end,

	[ClosePlayerDropDown.name] = function(p, _)
		return {
			isVisible = false,
			selectedPlayer = p.selectedPlayer,
		}
	end,

	[RemovePlayer.name] = function(p, p2)
		if p2.player == p.selectedPlayer then
			return {
				isVisible = false,
				selectedPlayer = nil,
			}
		end
		return p
	end,
})

return reducer