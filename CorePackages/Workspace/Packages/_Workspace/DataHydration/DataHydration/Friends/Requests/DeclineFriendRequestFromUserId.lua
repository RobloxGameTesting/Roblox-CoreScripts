local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local Friends = DataHydration.Friends
local myHttpRequest = require(Friends.Networking.myHttpRequest)
local normalizeFriendRequestError = require(Friends.Networking.normalizeFriendRequestError)

return function(p)
	local text = string.format("%s/users/%s/decline-friend-request", Url.FRIEND_URL, tostring(p))
	return myHttpRequest(text, "POST", { postBody = HttpService:JSONEncode({}) }):andThen(function()
		return nil
	end)
		:catch(function(err)
			error(normalizeFriendRequestError(err))
		end)
end