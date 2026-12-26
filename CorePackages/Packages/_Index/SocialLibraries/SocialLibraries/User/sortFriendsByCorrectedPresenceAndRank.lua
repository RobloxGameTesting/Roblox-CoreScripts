local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local RoduxPresence = dependencies.RoduxPresence
local UserModel = dependencies.UserModel
local t = dependencies.t
local PresenceType = RoduxPresence.Enums.PresenceType

local _ = {
	InGame = 3,
	Online = 2,
	InStudio = 1,
	Offline = 0,
}

local dict = {
	[PresenceType.InGame.rawValue()] = 3,
	[PresenceType.Online.rawValue()] = 2,
	[PresenceType.InStudio.rawValue()] = 1,
	[PresenceType.Offline.rawValue()] = 0,
}

local dict2 = {
	[UserModel.PresenceType.IN_GAME] = 3,
	[UserModel.PresenceType.ONLINE] = 2,
	[UserModel.PresenceType.IN_STUDIO] = 1,
	[UserModel.PresenceType.OFFLINE] = 0,
}

local function fn(p) -- 1 equivalent call inferred from this helper
	local userPresenceType = p.userPresenceType
	local lastLocation = p.lastLocation or ""
	if
		(userPresenceType == PresenceType.InGame or userPresenceType == PresenceType.InStudio)
		and #lastLocation == 0
	then
		return PresenceType.Online.rawValue()
	end
	return userPresenceType.rawValue()
end

local function fn2(p) -- 1 equivalent call inferred from this helper
	local presence = p.presence
	local lastLocation = p.lastLocation or ""

	if
		(presence == UserModel.PresenceType.IN_GAME or presence == UserModel.PresenceType.IN_STUDIO)
		and #lastLocation == 0
	then
		return UserModel.PresenceType.ONLINE
	end
	return presence
end

local function fn3(p) -- 2 equivalent calls inferred from this helper
	local result = fn(p) -- inferred equivalent call
	return t.number(result) and dict[result] or dict[PresenceType.Offline]
end

local function fn4(p) -- 2 equivalent calls inferred from this helper
	local result = fn2(p) -- inferred equivalent call
	return t.string(result) and dict2[result] or dict2[UserModel.PresenceType.OFFLINE]
end

local function fn5(a, b) -- 1 equivalent call inferred from this helper
	local result = 0
	local result2 = 0

	if a.userPresenceType and b.userPresenceType then
		result = fn3(a) -- inferred equivalent call
		result2 = fn3(b) -- inferred equivalent call
	elseif a.presence and b.presence then
		result = fn4(a) -- inferred equivalent call
		result2 = fn4(b) -- inferred equivalent call
	end

	return result, result2
end

local function fn6(a, b) -- 1 equivalent call inferred from this helper
	return a.username or a.name or "", b.username or b.name or ""
end

return function(a, b): boolean
	local v, v2 = fn5(a, b) -- inferred equivalent call
	if v ~= v2 then
		return v > v2
	end

	local friendRank = t.number(a.friendRank) and a.friendRank or 0
	local friendRank2 = t.number(b.friendRank) and b.friendRank or 0
	if friendRank ~= friendRank2 then
		return friendRank < friendRank2
	end

	local displayName = t.string(a.displayName) and a.displayName or ""
	local displayName2 = t.string(b.displayName) and b.displayName or ""
	if string.lower(displayName) ~= string.lower(displayName2) then
		return string.lower(displayName) < string.lower(displayName2)
	end
	local text, text2 = fn6(a, b) -- inferred equivalent call
	return string.lower(text) < string.lower(text2)
end