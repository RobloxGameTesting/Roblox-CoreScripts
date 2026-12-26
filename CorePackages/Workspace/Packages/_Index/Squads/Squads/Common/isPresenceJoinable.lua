local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadMemberJoinDialogAndOverflowMenu = require(Squads.Flags.FFlagSquadMemberJoinDialogAndOverflowMenu)
local presenceType = require(parent.DataHydration).Presence.PresenceEnums.PresenceType

local function isPresenceJoinable(data): boolean
	if not data then
		return false
	end
	local inGame = presenceType.InGame
	if data.userPresenceType ~= inGame or data.gameId == game.JobId then
		return false
	end
	if FFlagSquadMemberJoinDialogAndOverflowMenu then
		return data.placeId ~= nil and data.placeId ~= ""
	end
	return data.placeId ~= ""
end

return isPresenceJoinable