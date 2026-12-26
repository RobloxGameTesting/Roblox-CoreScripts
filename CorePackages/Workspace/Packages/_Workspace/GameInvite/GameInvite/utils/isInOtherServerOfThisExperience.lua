local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local DataHydration = require(parent.DataHydration)

local isInThisServer = require(script.Parent.isInThisServer)

local InGame = DataHydration.Presence.PresenceEnums.PresenceType.InGame

local function isInThisUniverse(p, universeId: string): boolean -- 1 equivalent call inferred from this helper
	return universeId ~= "" and universeId ~= "0" and p.universeId == universeId
end

local function isInAnotherServer(player, kind: string): boolean -- 1 equivalent call inferred from this helper
	return kind ~= "" and player.gameId ~= "" and not isInThisServer(player, kind)
end

local function isInOtherServerOfThisExperience(player, universeId: string, p: string)
	return player ~= nil
		and player.userPresenceType == InGame
		and isInThisUniverse(player, universeId) -- inferred equivalent call
		and isInAnotherServer(player, p) -- inferred equivalent call
end

return isInOtherServerOfThisExperience