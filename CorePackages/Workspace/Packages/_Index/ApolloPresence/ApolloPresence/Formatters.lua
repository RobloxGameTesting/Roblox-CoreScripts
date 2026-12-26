local ApolloPresence = script:FindFirstAncestor("ApolloPresence")
local parent = ApolloPresence.Parent

local Cryo = require(parent.Cryo)

local GraphQLServer = require(parent.GraphQLServer)
local presenceType = GraphQLServer.types.PresenceType

local dict = {
	[presenceType.Offline] = 0,
	[presenceType.Online] = 1,
	[presenceType.InGame] = 2,
	[presenceType.InStudio] = 3,
}

local foldLeft = Cryo.List.foldLeft(Cryo.Dictionary.keys(dict), function(dict2, key)
	dict2[tostring(dict[key])] = key
	return dict2
end, {})

local function convertToStringWithDefault(id): string -- 4 equivalent calls inferred from this helper
	return if id then tostring(id) else ""
end

local function formatNumberToPresenceType(userPresenceNumber) -- 1 equivalent call inferred from this helper
	return userPresenceNumber and foldLeft[tostring(userPresenceNumber)] or presenceType.Offline
end

local function formatPresenceTypeToNumber(key)
	return key and dict[key] or dict[presenceType.Offline]
end

local function formatUserPresence(data)
	return {
		id = data.id,
		userPresenceType =
			if data.userPresenceType then data.userPresenceType else formatNumberToPresenceType(data.userPresenceNumber), -- inferred equivalent call
		lastLocation = data.lastLocation or "",
		lastOnline = data.lastOnline or "",
		gameId = convertToStringWithDefault(data.gameId), -- inferred equivalent call
		placeId = convertToStringWithDefault(data.placeId), -- inferred equivalent call
		rootPlaceId = convertToStringWithDefault(data.rootPlaceId), -- inferred equivalent call
		universeId = convertToStringWithDefault(data.universeId), -- inferred equivalent call
	}
end

return {
	formatNumberToPresenceType = formatNumberToPresenceType,
	formatPresenceTypeToNumber = formatPresenceTypeToNumber,
	formatUserPresence = formatUserPresence,
}