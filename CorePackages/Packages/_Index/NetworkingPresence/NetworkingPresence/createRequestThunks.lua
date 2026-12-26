local networkRequests = script.Parent.networkRequests

local createGetPresencesFromUserIds = require(networkRequests.createGetPresencesFromUserIds)
local createSetInvisibilityStatus = require(networkRequests.createSetInvisibilityStatus)
local networkingPresenceTypes = require(script.Parent.networkingPresenceTypes)

local function createRequestThunks(p)
	return {
		GetPresencesFromUserIds = createGetPresencesFromUserIds(p),
		SetInvisibilityStatus = createSetInvisibilityStatus(p),
	}
end

return createRequestThunks