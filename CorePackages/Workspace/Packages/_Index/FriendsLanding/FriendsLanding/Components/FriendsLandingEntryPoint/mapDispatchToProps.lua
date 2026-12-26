local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local Promise = dependencies.Promise
local t = dependencies.t

local FriendsNetworking = dependencies.FriendsNetworking

local strictInterface = t.strictInterface({
	localUserId = t.string,
	inactiveFriendsNetworkRequestStatus = t.string,
	onResolve = t.union(t.callback, t.table),
	onError = t.union(t.callback, t.table),
})

return function(callback)
	return {
		refreshPageData = function(p)
			assert(strictInterface(p))

			local list = {}
			table.insert(list, callback(FriendsNetworking.GetFriendRequestsCount.API()))
			return Promise.all(list):andThen(p.onResolve):catch(p.onError)
		end,

		getFriendRequestsCount = function()
			return callback(FriendsNetworking.GetFriendRequestsCount.API())
		end,
	}
end