local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local Friends = DataHydration.Friends
local myHttpRequest = require(Friends.Networking.myHttpRequest)
local normalizeFriendRequestError = require(Friends.Networking.normalizeFriendRequestError)

return function(p, p2)
	local fn = p2 or myHttpRequest
	local text = string.format("%s/contacts/%s/request-friendship", Url.FRIEND_URL, tostring(p))
	return fn(text, "POST", { postBody = HttpService:JSONEncode({}) }):andThen(function()
		return nil
	end)
		:catch(function(err)
			error(normalizeFriendRequestError(err))
		end)
end