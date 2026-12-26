local LegacyFriendsRodux = script:FindFirstAncestor("LegacyFriendsRodux")
local parent = LegacyFriendsRodux.Parent

local UsersGetFriendCount = require(LegacyFriendsRodux.Requests).UsersGetFriendCount
local SetFriendCount = require(LegacyFriendsRodux.Actions).SetFriendCount

local isNewFriendsEndpointsEnabled = require(parent.SharedFlags).isNewFriendsEndpointsEnabled
local FFlagRemoveUnusedFriendCountRoduxSlice = require(parent.SharedFlags).FFlagRemoveUnusedFriendCountRoduxSlice

return function(p)
	return function(object)
		return UsersGetFriendCount(p):andThen(function(p)
			local responseBody = p.responseBody

			if not FFlagRemoveUnusedFriendCountRoduxSlice then
				if isNewFriendsEndpointsEnabled() then
					if responseBody.count then
						object:dispatch(SetFriendCount(responseBody.count))
					end
				elseif responseBody.success and responseBody.count then
					object:dispatch(SetFriendCount(responseBody.count))
				end
			end

			return responseBody.count
		end)
	end
end