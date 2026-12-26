local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local Friends = DataHydration.Friends
local myHttpRequest = require(Friends.Networking.myHttpRequest)

return function(p)
	if p == nil or tostring(p) == "" then
		return Promise.reject("GetFriendsCountFromUserId called with nil userId")
	end

	local text = string.format("%s/users/%s/friends/count", Url.FRIEND_URL, tostring(p))

	return myHttpRequest(text, "GET"):andThen(function(p)
		return if p then p.responseBody else nil
	end)
end