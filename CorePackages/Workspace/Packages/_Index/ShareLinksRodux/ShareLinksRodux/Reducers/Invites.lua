local parent = script.Parent.Parent
local actions = parent.Actions

local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local Rodux = require(parent2.Rodux)

local SetShareInviteLink = require(actions.SetShareInviteLink)
local ClearShareInviteLink = require(actions.ClearShareInviteLink)

local v = {}

return function(p)
	local shareLinksNetworking = p.shareLinksNetworking

	return Rodux.createReducer(v, {
		[shareLinksNetworking.GenerateLink.Succeeded.name] = function(p, p2)
			return Cryo.Dictionary.join(p, { ShareInviteLink = p2.responseBody })
		end,

		[SetShareInviteLink.name] = function(p, p2)
			return Cryo.Dictionary.join(p, { ShareInviteLink = p2.shareInviteLink })
		end,

		[ClearShareInviteLink.name] = function(p, _)
			return Cryo.Dictionary.join(p, { ShareInviteLink = Cryo.None })
		end,
	})
end