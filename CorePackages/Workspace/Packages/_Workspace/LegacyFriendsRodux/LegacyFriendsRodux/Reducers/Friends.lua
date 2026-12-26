local LegacyFriendsRodux = script:FindFirstAncestor("LegacyFriendsRodux")
local parent = LegacyFriendsRodux.Parent

local Immutable = require(parent.AppCommonLib).Immutable
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus

local FetchUserFriendsStarted = require(LegacyFriendsRodux.Actions).FetchUserFriendsStarted
local FetchUserFriendsFailed = require(LegacyFriendsRodux.Actions).FetchUserFriendsFailed
local FetchUserFriendsCompleted = require(LegacyFriendsRodux.Actions).FetchUserFriendsCompleted

local function setFieldPerUser(dict, key, userId, p)
	local v = dict[key] or {}
	return Immutable.JoinDictionaries(dict, {
		[key] = Immutable.JoinDictionaries(v, { [userId] = p }),
	})
end

local function setRetrievalStatus(p, userId, value) -- 3 equivalent calls inferred from this helper
	return setFieldPerUser(p, "retrievalStatus", userId, value)
end

local function setRetrievalFailureResponse(p, userId, response) -- 1 equivalent call inferred from this helper
	return setFieldPerUser(p, "retrievalFailureResponse", userId, response)
end

return function(p, data)
	p = p or {
		retrievalStatus = {},
		retrievalFailureResponse = {},
	}

	if data.type == FetchUserFriendsStarted.name then
		p = setRetrievalStatus(p, data.userId, retrievalStatus.Fetching) -- inferred equivalent call
		return p
	elseif data.type == FetchUserFriendsFailed.name then
		p = setRetrievalStatus(p, data.userId, retrievalStatus.Failed) -- inferred equivalent call
		p = setRetrievalFailureResponse(p, data.userId, data.response) -- inferred equivalent call
	elseif data.type == FetchUserFriendsCompleted.name then
		p = setRetrievalStatus(p, data.userId, retrievalStatus.Done) -- inferred equivalent call
	end

	return p
end