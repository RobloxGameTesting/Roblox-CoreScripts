local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local FollowingsUrlBuilder = require(script.Parent.FollowingsUrlBuilder)

local function fetchFollowing(p: string)
	local localPlayerUserId = getLocalPlayerUserId()
	if not localPlayerUserId or localPlayerUserId <= 0 then
		return Promise.reject({
			ClientError = "Missing or invalid local player ID",
			message = "Cannot fetch following status: missing or invalid local player ID",
		})
	end

	local followingStatusUrl = FollowingsUrlBuilder.buildFollowingStatusUrl(tostring(localPlayerUserId), p)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(followingStatusUrl, "GET")
end

return fetchFollowing