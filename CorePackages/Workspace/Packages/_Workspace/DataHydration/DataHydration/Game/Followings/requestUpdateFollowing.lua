local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local FollowingsUrlBuilder = require(script.Parent.FollowingsUrlBuilder)

local function requestUpdateFollowing(p: string, flag: boolean)
	local localPlayerUserId = getLocalPlayerUserId()
	if not localPlayerUserId or localPlayerUserId <= 0 then
		return Promise.reject({
			ClientError = "Missing or invalid local player ID",
			message = "Cannot update following status: missing or invalid local player ID",
		})
	end

	local followingUpdateUrl = FollowingsUrlBuilder.buildFollowingUpdateUrl(tostring(localPlayerUserId), p)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
	})

	local text = flag and "POST" or "DELETE"
	local v = {
		postBody = if flag then HttpService:JSONEncode({}) else nil,
	}
	return config(followingUpdateUrl, text, v)
end

return requestUpdateFollowing