local DataHydration = script:FindFirstAncestor("DataHydration")
local FFlagPresenceLocationType = require(DataHydration.Parent.SharedFlags).FFlagPresenceLocationType
local PresenceType = require(script.Parent.Enums.PresenceType)

local dict = {
	[0] = PresenceType.Offline,
	[1] = PresenceType.Online,
	[2] = PresenceType.InGame,
	[3] = PresenceType.InStudio,
}

local function coerceStringField(p): string -- 5 equivalent calls inferred from this helper
	if p == nil then
		return ""
	end
	return tostring(p)
end

local function mapRawPresenceTypeToEnum(userPresenceType)
	if type(userPresenceType) == "number" then
		return dict[userPresenceType] or PresenceType.Offline
	end
	if
		type(userPresenceType) == "string"
		and (
			userPresenceType == "Offline"
			or userPresenceType == "Online"
			or userPresenceType == "InGame"
			or userPresenceType == "InStudio"
		)
	then
		return userPresenceType
	end

	if
		userPresenceType == PresenceType.Offline
		or userPresenceType == PresenceType.Online
		or userPresenceType == PresenceType.InGame
		or userPresenceType == PresenceType.InStudio
	then
		return userPresenceType
	end
	return PresenceType.Offline
end

local function fromApiPresenceTable(data, p)
	local userId = data and data.userId or p

	if not data or type(data) ~= "table" or not userId then
		return nil
	end

	return {
		id = tostring(userId),
		userPresenceType = mapRawPresenceTypeToEnum(data.userPresenceType),
		lastLocation = coerceStringField(data.lastLocation), -- inferred equivalent call
		lastOnline = data.lastOnline,
		gameId = coerceStringField(data.gameId), -- inferred equivalent call
		placeId = coerceStringField(data.placeId), -- inferred equivalent call
		rootPlaceId = coerceStringField(data.rootPlaceId), -- inferred equivalent call
		universeId = coerceStringField(data.universeId), -- inferred equivalent call
		locationType = if FFlagPresenceLocationType then data.locationType else nil,
	}
end

return fromApiPresenceTable