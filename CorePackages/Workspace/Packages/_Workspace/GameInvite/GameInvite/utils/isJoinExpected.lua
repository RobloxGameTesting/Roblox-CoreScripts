local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local DataHydration = require(parent.DataHydration)
local userModel = require(parent.UserLib).Models.UserModel

local isInThisServer = require(script.Parent.isInThisServer)

local InGame = DataHydration.Presence.PresenceEnums.PresenceType.InGame

local function isJoinExpected(p, p2, p3: string): boolean
	if p ~= nil then
		return p.userPresenceType == InGame and not isInThisServer(p, p3)
	end
	return p2 == nil or p2.presence == userModel.PresenceType.IN_GAME
end

return isJoinExpected