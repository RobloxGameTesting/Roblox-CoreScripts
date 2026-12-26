local User = require(script.Parent.User)

local count = 0

local function fn(): string -- 1 equivalent call inferred from this helper
	count += 1
	return tostring(count)
end

local MockUser = {}
MockUser.__index = MockUser

function MockUser.new()
	local user = User.new()

	user.id = fn() -- inferred equivalent call

	user.isFetching = false
	user.isFriend = false
	user.friendRank = 0
	user.lastLocation = nil
	user.name = "USER NAME"
	user.universeId = nil
	user.placeId = nil
	user.rootPlaceId = nil
	user.gameInstanceId = nil
	user.presence = User.PresenceType.OFFLINE
	user.membership = nil
	user.thumbnails = nil
	user.lastOnline = nil
	user.displayName = "DN+" .. user.name
	user.externalAppDisplayName = "EXTERNAL APP DISPLAY NAME"
	user.hasVerifiedBadge = false
	user.hasRobloxSubscription = false

	setmetatable(user, { __index = User })

	return user
end

function MockUser.mockEndpointResponse()
	return {
		created = "0001-01-01T06:00:00Z",
		displayName = "DN+12345",
		friendFrequentRank = 1,
		friendFrequentScore = 2,
		id = 12345,
		isBanned = false,
		isDeleted = false,
		isOnline = false,
		name = "USER NAME",
		presenceType = 0,
		hasVerifiedBadge = false,
	}
end

return MockUser