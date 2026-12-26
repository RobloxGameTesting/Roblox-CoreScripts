local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local Players = dependencies.Players

local llama = dependencies.llama
local RoduxFriends = dependencies.RoduxFriends

return function(p: string?)
	local function friendshipCreatedWithUser(user)
		return RoduxFriends.Actions.FriendshipCreated(user.id, p or tostring(Players.LocalPlayer.UserId))
	end

	return {
		AddUser = function(p)
			if p.user.isFriend then
				return { friendshipCreatedWithUser(p.user) }
			end
			return { p }
		end,

		AddUsers = function(p)
			return llama.Dictionary.values(llama.Dictionary.map(p.users, function(user, _)
				if user.isFriend then
					return friendshipCreatedWithUser(user)
				end

				return nil
			end))
		end,

		SetFriendRequestsCount = function(friendRequestsCount)
			return { RoduxFriends.Actions.RequestReceivedCountUpdated(friendRequestsCount.count) }
		end,
	}
end