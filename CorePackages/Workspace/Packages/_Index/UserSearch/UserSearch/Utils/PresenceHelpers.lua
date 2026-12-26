local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local LocalTypes = require(UserSearch.Common.LocalTypes)
local RoduxPresence = require(UserSearch.Rodux.RoduxPresence)
local PresenceType = RoduxPresence.Enums.PresenceType
local FFlagUserSearchPresenceStoreMigration = require(UserSearch.Flags.FFlagUserSearchPresenceStoreMigration)

local presenceType = if FFlagUserSearchPresenceStoreMigration
	then require(parent.DataHydration).Presence.PresenceEnums.PresenceType
	else nil

local function isUserOnline(p): boolean
	if FFlagUserSearchPresenceStoreMigration then
		return p == presenceType.Online or p == presenceType.InStudio or p == presenceType.InGame
	end

	return p == PresenceType.Online or p == PresenceType.InStudio or p == PresenceType.InGame
end

local function isUserInGame(p): boolean
	if not p or not p.universeId then
		return false
	end

	if FFlagUserSearchPresenceStoreMigration then
		return p.userPresenceType == presenceType.InGame
	end

	return p.userPresenceType == PresenceType.InGame
end

return {
	isUserOnline = isUserOnline,
	isUserInGame = isUserInGame,
}