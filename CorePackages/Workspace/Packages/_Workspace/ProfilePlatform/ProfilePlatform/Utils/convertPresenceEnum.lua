local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local Presence = require(ProfilePlatform.Rodux.Presence)
local PresenceType = Presence.Enums.PresenceType
local Enums = require(ProfilePlatform.Common.Enums)

local offlines = {
	[PresenceType.Offline] = Enums.PresenceTypes.Offline,
	[PresenceType.Online] = Enums.PresenceTypes.Online,
	[PresenceType.InGame] = Enums.PresenceTypes.InGame,
	[PresenceType.InStudio] = Enums.PresenceTypes.InStudio,
	Offline = Enums.PresenceTypes.Offline,
	Online = Enums.PresenceTypes.Online,
	InGame = Enums.PresenceTypes.InGame,
	InStudio = Enums.PresenceTypes.InStudio,
}

return function(key: string, p: number?)
	local offline = offlines[key] or Enums.PresenceTypes.Offline

	if offline == Enums.PresenceTypes.InGame and p == nil then
		return Enums.PresenceTypes.Online
	end

	return offline
end