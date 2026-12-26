local Players = game:GetService("Players")
local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local GetFFlagInviteListRerank = require(parent.SharedFlags).GetFFlagInviteListRerank

local User = {}

User.PresenceType = {
	OFFLINE = "OFFLINE",
	ONLINE = "ONLINE",
	IN_GAME = "IN_GAME",
	IN_STUDIO = "IN_STUDIO",
}

function User.new()
	return {}
end

function User.fromData(id, p, isFriend, friendRank)
	local user = User.new()

	user.id = tostring(id)

	user.isFetching = false
	user.isFriend = isFriend
	user.friendRank = friendRank or 0
	user.lastLocation = nil
	user.name = p
	user.displayName = p
	user.externalAppDisplayName = p
	user.universeId = nil
	user.placeId = nil
	user.rootPlaceId = nil
	user.gameInstanceId = nil

	user.presence = Players.LocalPlayer and user.id == tostring(Players.LocalPlayer.UserId) and User.PresenceType.ONLINE
		or nil

	user.DEPRECATED_thumbnails = nil
	user.lastOnline = nil

	return user
end

function User.fromDataTable(data)
	local user = User.new()

	user.id = tostring(data.id)
	user.isFriend = data.isFriend
	user.friendRank = data.friendRank
	user.presence = Players.LocalPlayer and user.id == tostring(Players.LocalPlayer.UserId) and User.PresenceType.ONLINE
		or nil

	user.isFetching = false
	user.lastLocation = nil
	user.name = data.name
	user.displayName = data.displayName or data.name
	user.externalAppDisplayName = data.externalAppDisplayName
	user.universeId = nil
	user.placeId = nil
	user.rootPlaceId = nil
	user.gameInstanceId = nil
	user.DEPRECATED_thumbnails = nil
	user.lastOnline = nil
	user.hasVerifiedBadge = data.hasVerifiedBadge

	if GetFFlagInviteListRerank() then
		user.friendFrequentRank = data.friendFrequentRank
	end

	return user
end

function User.compare(a, b): boolean
	assert(not (a == nil and b == nil), "user1 and user2 cannot both be nil")
	assert(a == nil or typeof(a) == "table", "user1 must be a table or nil")
	assert(b == nil or typeof(b) == "table", "user2 must be a table or nil")

	if not a or not b then
		return false
	end

	for k, v in pairs(b) do
		if a[k] ~= v then
			return false
		end
	end

	for k, value in pairs(a) do
		if b[k] ~= value then
			return false
		end
	end

	return true
end

function User.userPresenceToText(object, userId)
	local presence = userId.presence
	local lastLocation = userId.lastLocation

	if not presence then
		return ""
	end

	if presence == User.PresenceType.OFFLINE then
		return object:Format("Common.Presence.Label.Offline")
	elseif presence == User.PresenceType.ONLINE then
		return object:Format("Common.Presence.Label.Online")
	elseif presence == User.PresenceType.IN_GAME or presence == User.PresenceType.IN_STUDIO then
		if lastLocation ~= nil then
			return lastLocation
		end
		return object:Format("Common.Presence.Label.Online")
	end
end

return User