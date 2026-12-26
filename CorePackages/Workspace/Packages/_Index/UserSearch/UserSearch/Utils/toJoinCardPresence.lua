local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local SocialCommon = require(parent.SocialCommon)
local PresenceTypes = SocialCommon.Enums.PresenceTypes

local LocalTypes = require(UserSearch.Common.LocalTypes)

local function toIdString(id): string -- 4 equivalent calls inferred from this helper
	return if id ~= nil then tostring(id) else ""
end

local function toJoinCardPresence(data, id: string)
	return {
		gameId = toIdString(data.gameId), -- inferred equivalent call
		id = id,
		lastLocation = data.lastLocation or "",
		lastOnline = data.lastOnline or "",
		placeId = toIdString(data.placeId), -- inferred equivalent call
		rootPlaceId = toIdString(data.rootPlaceId), -- inferred equivalent call
		universeId = toIdString(data.universeId), -- inferred equivalent call
		userPresenceType = PresenceTypes.InGame,
	}
end

return toJoinCardPresence