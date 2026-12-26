local SocialReducerAdaptors = script:FindFirstAncestor("SocialReducerAdaptors")
local dependencies = require(SocialReducerAdaptors.dependencies)
local Players = dependencies.Players
local llama = dependencies.llama

return function(p, p2: string?)
	local function friendshipCreatedWithUser(user)
		return p.Actions.FriendshipCreated(user.id, p2 or tostring(Players.LocalPlayer.UserId))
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
			return { p.Actions.RequestReceivedCountUpdated(friendRequestsCount.count) }
		end,
	}
end