local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Promise = require(parent.Promise)
local Url = require(parent.Http).Url
local SharedFlags = require(parent.SharedFlags)

local FFlagFriendsSignalMigrationTelemetry = SharedFlags.FFlagFriendsSignalMigrationTelemetry
local FFlagFriendsSkipInvalidUserIdFetches = require(DataHydration.Flags.FFlagFriendsSkipInvalidUserIdFetches)
local Friends = DataHydration.Friends
local isInvalidUserId = require(Friends.isInvalidUserId)
local myHttpRequest = require(Friends.Networking.myHttpRequest)
local FriendsRequestTelemetry = require(script.Parent.FriendsRequestTelemetry)

local function collectFriendIdsFromResponse(responseBody)
	local friendIdsFromResponse = {}
	for _, v in responseBody and responseBody.PageItems or {} do
		if v.id ~= nil then
			table.insert(friendIdsFromResponse, tostring(v.id))
		end
	end
	return friendIdsFromResponse
end

return function(p, data)
	if FFlagFriendsSkipInvalidUserIdFetches then
		if isInvalidUserId(p) then
			return Promise.reject(`GetFindFriendsPage called with invalid userId: {p}`)
		end
	elseif p == nil or tostring(p) == "" then
		return Promise.reject("GetFindFriendsPage called with nil userId")
	end

	local limit = data.limit
	local text = string.format("%s/users/%s/friends/find?limit=%d", Url.FRIEND_URL, tostring(p), limit)

	local cursor = data.cursor
	if cursor and cursor ~= "" then
		text = string.format("%s&cursor=%s", text, HttpService:UrlEncode(cursor))
	end

	local sort = data.sort
	if sort ~= nil then
		text = string.format("%s&userSort=%d", text, sort)
	end

	local requestId = if FFlagFriendsSignalMigrationTelemetry then FriendsRequestTelemetry.generateRequestId() else nil

	local requestOptions
	if FFlagFriendsSignalMigrationTelemetry then
		requestOptions = FriendsRequestTelemetry.getRequestOptions(requestId)
	end

	return myHttpRequest(text, "GET", requestOptions):andThen(function(p)
		local responseBody = if p then p.responseBody else nil
		if FFlagFriendsSignalMigrationTelemetry and requestId and responseBody then
			FriendsRequestTelemetry.emitFindFriendsResponse(requestId, collectFriendIdsFromResponse(responseBody))
		end
		return responseBody
	end)
end