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

local function fn(rawValue: number?) -- 2 equivalent calls inferred from this helper
	return t.number(rawValue) and dict[rawValue] or dict[PresenceType.Offline]
end

local function fn2(presence: string?) -- 2 equivalent calls inferred from this helper
	return t.string(presence) and dict2[presence] or dict2[UserModel.PresenceType.OFFLINE]
end

local function fn3(a, b)
	local result = 0
	local result2 = 0

	if a.userPresenceType and b.userPresenceType then
		result = fn(a.userPresenceType.rawValue()) -- inferred equivalent call
		result2 = fn(b.userPresenceType.rawValue()) -- inferred equivalent call
	elseif a.presence and b.presence then
		result = fn2(a.presence) -- inferred equivalent call
		result2 = fn2(b.presence) -- inferred equivalent call
	end

	return result, result2
end

local function fn4(a, b) -- 1 equivalent call inferred from this helper
	return a.username or a.name or "", b.username or b.name or ""
end

return function(a, b): boolean
	local v, v2 = fn3(a, b)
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
	local text, text2 = fn4(a, b) -- inferred equivalent call
	return string.lower(text) < string.lower(text2)
end