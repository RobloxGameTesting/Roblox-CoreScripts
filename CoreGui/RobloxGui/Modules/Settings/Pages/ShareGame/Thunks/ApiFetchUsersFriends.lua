local CorePackages = game:GetService("CorePackages")

local Requests = require(CorePackages.Workspace.Packages.Http).Requests

local Promise = require(CorePackages.Packages.Promise)
local apiFetchUsersPresences = require(CorePackages.Workspace.Packages.UserLib).Thunks.ApiFetchUsersPresences
local DEPRECATED_UsersGetFriends = Requests.DEPRECATED_UsersGetFriends
local fetchUserFriendsStarted = require(CorePackages.Workspace.Packages.LegacyFriendsRodux).Actions.FetchUserFriendsStarted
local fetchUserFriendsFailed = require(CorePackages.Workspace.Packages.LegacyFriendsRodux).Actions.FetchUserFriendsFailed
local fetchUserFriendsCompleted = require(CorePackages.Workspace.Packages.LegacyFriendsRodux).Actions.FetchUserFriendsCompleted
local userModel = require(CorePackages.Workspace.Packages.UserLib).Models.UserModel
local updateUsers = require(CorePackages.Workspace.Packages.UserLib).Thunks.UpdateUsers

local GetFFlagInviteListRerank = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagInviteListRerank

return function(p, p2, _, p3)
	return function(object)
		object:dispatch(fetchUserFriendsStarted(p2))

		return DEPRECATED_UsersGetFriends(p, p2, p3)
			:andThen(function(p)
				local responseBody = p.responseBody

				local result = {}
				local byId = {}
				for friendRank, v in pairs(responseBody.data) do
					local id = tostring(v.id)
					v.isFriend = true

					if GetFFlagInviteListRerank() then
						v.friendRank = friendRank
					end

					local result2 = userModel.fromDataTable(v)

					table.insert(result, id)
					byId[result2.id] = result2
				end
				object:dispatch(updateUsers(byId))

				return result
			end)
			:andThen(function(p4)
				return object:dispatch(apiFetchUsersPresences(p, p4))
			end)
			:andThen(function(p)
				object:dispatch(fetchUserFriendsCompleted(p2))

				return Promise.resolve(p)
			end, function(err)
				object:dispatch(fetchUserFriendsFailed(p2, err))
				return Promise.reject(err)
			end)
	end
end