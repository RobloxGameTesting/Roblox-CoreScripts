local PlayerResolver = {}
local findAvatarHeadshotById = require(script.Parent.Parent.connectors.PlayerConnector).findAvatarHeadshotById
local generatedTypes = require(script.Parent.Parent.generatedTypes)

PlayerResolver.default = {
	Player = {
		avatarHeadshot = function(p, _, p2, _)
			local fetchImpl = p2.fetchImpl
			return findAvatarHeadshotById(p.id, fetchImpl)
		end,
	},
}

return PlayerResolver