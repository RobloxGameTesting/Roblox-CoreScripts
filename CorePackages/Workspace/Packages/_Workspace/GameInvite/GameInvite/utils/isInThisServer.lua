local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local DataHydration = require(parent.DataHydration)

local function isInThisServer(player, gameId: string): boolean
	return player ~= nil and gameId ~= "" and player.gameId == gameId
end

return isInThisServer