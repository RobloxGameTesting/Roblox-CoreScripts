local RoduxShareLinks = script:FindFirstAncestor("RoduxShareLinks")
local parent = RoduxShareLinks.Parent
local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)
local Actions = RoduxShareLinks.Actions

local SetShareInviteLink = require(Actions.SetShareInviteLink)
local ClearShareInviteLink = require(Actions.ClearShareInviteLink)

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