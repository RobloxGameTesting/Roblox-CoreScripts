local Players = game:GetService("Players")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local NetworkingFriends = require(AppChat.Http.NetworkingFriends)
local Promise = require(parent.Promise)
local RoduxNetworking = require(AppChat.Http.RoduxNetworking)
local addUsers = require(parent.UserLib).Actions.AddUsers
local setUserIsFriend = require(parent.UserLib).Actions.SetUserIsFriend
local userModel = require(parent.UserLib).Models.UserModel

return function()
	return function(object)
		local localPlayer = Players.LocalPlayer

		assert(localPlayer, "Local Player not found")
		local userId = localPlayer.UserId

		local status = NetworkingFriends.GetFriendsFromUserId.getStatus(object:getState(), userId)
		if status == RoduxNetworking.Enum.NetworkStatus.Fetching then
			return Promise.resolve({})
		end

		return object:dispatch(NetworkingFriends.GetFriendsFromUserId.API(userId))
			:andThen(function(p)
				local data = p.responseBody.data
				local state = object:getState()
				local users = state.Users or {}

				local byId = {}

				for _, v in ipairs(data) do
					local id = tostring(v.id)

					if users[id] == nil then
						byId[id] = userModel.fromDataTable({
							id = v.id,
							name = v.name,
							displayName = v.displayName,
							isFriend = true,
						})
					else
						object:dispatch(setUserIsFriend(id, true))
					end
				end

				object:dispatch(addUsers(byId))

				return p
			end)
			:catch(function(err)
				warn("NetworkingFriends failure in getAllFriendsAsync, Status: " .. tostring(err))
			end)
	end
end