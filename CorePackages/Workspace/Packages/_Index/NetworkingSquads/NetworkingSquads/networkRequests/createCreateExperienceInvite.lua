local HttpService = game:GetService("HttpService")

local SQUAD_URL = require(script.Parent.Parent.SQUAD_URL)
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

local Packages = script:FindFirstAncestor("Packages")
local FFlagEnableSquadRegroupExperimentation = require(Packages.SharedFlags).FFlagEnableSquadRegroupExperimentation
local FFlagEnablePrivatePartyStartJoin = require(Packages.SharedFlags).FFlagEnablePrivatePartyStartJoin

return function(p)
	local roduxNetworking = p.roduxNetworking
	local post = roduxNetworking.POST("CreateExperienceInvite", function(callback, data)
		return callback(SQUAD_URL):path("group-up"):path("v1"):path("invite-to-experience"):body({
			membershipEntityId = data.membershipEntityId,
			placeId = data.placeId,
			requestId = HttpService:GenerateGUID(false),
			voteIdentifier = data.voteIdentifier,
			source = if FFlagEnableSquadRegroupExperimentation then data.source else nil,
			inviteType = if FFlagEnablePrivatePartyStartJoin then data.inviteType else nil,
		})
	end)

	return post
end