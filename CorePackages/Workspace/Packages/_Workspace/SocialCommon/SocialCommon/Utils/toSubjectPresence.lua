local SocialCommon = script:FindFirstAncestor("SocialCommon")

local PresenceTypes = require(SocialCommon.Enums.PresenceTypes)

local function toSubjectPresence(data)
	return {
		locationString = data.lastLocation,
		locationPlaceId = data.placeId,
		locationRootPlaceId = data.rootPlaceId,
		locationUniverseId = data.universeId,
		status = data.userPresenceType,
	}
end

return toSubjectPresence