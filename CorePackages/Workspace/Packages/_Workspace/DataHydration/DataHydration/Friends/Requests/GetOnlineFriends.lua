local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local FFlagFriendsSignalMigrationTelemetry = require(parent.SharedFlags).FFlagFriendsSignalMigrationTelemetry
local FFlagFriendsSkipInvalidUserIdFetches = require(DataHydration.Flags.FFlagFriendsSkipInvalidUserIdFetches)
local Friends = DataHydration.Friends
local isInvalidUserId = require(Friends.isInvalidUserId)
local myHttpRequest = require(Friends.Networking.myHttpRequest)
local FriendsRequestTelemetry = require(script.Parent.FriendsRequestTelemetry)

local function collectFriendIdsFromResponse(responseBody)
	local friendIdsFromResponse = {}
	for _, v in responseBody and responseBody.data or {} do
		if v.id ~= nil then
			table.insert(friendIdsFromResponse, tostring(v.id))
		end
	end
	return friendIdsFromResponse
end

return function(p, flag: boolean?)
	if FFlagFriendsSkipInvalidUserIdFetches then
		if isInvalidUserId(p) then
			return Promise.reject(`GetOnlineFriends called with invalid userId: {p}`)
		end
	elseif p == nil or tostring(p) == "" then
		return Promise.reject("GetOnlineFriends called with nil userId")
	end

	local requestId =
		if FFlagFriendsSignalMigrationTelemetry then FriendsRequestTelemetry.generateRequestId(flag) else nil

	local requestOptions
	if FFlagFriendsSignalMigrationTelemetry then
		requestOptions = FriendsRequestTelemetry.getRequestOptions(requestId)
	end

	local text = string.format("%s/users/%s/friends/online", Url.FRIEND_URL, tostring(p))

	return myHttpRequest(text, "GET", requestOptions):andThen(function(p)
		local responseBody = if p then p.responseBody else nil
		if FFlagFriendsSignalMigrationTelemetry and requestId and responseBody then
			FriendsRequestTelemetry.emitGetAllOnlineFriendsResponse(
				requestId,
				collectFriendIdsFromResponse(responseBody)
			)
		end
		return responseBody
	end)
end