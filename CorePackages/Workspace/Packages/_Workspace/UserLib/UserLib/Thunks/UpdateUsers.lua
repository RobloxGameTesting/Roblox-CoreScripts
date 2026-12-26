local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local User = require(UserLib.Models.User)
local AddUsers = require(UserLib.Actions.AddUsers)
local setFriendCount = require(parent.LegacyFriendsRodux).Actions.SetFriendCount
local FFlagRemoveUnusedFriendCountRoduxSlice = require(parent.SharedFlags).FFlagRemoveUnusedFriendCountRoduxSlice

return function(items)
	return function(object)
		local sum = 0
		local byId = {}

		for _, item in pairs(items) do
			local flag = false
			local id = item.id
			local isFriend = item.isFriend
			local v = 0

			assert(typeof(isFriend) == "boolean", "Expected isFriend to be a string")

			local user = object:getState().Users[id]
			if user then
				if not User.compare(user, item) then
					flag = true
					if user.isFriend ~= isFriend then
						v = if isFriend then 1 else -1
					end
				end
			else
				flag = true
				v = if isFriend then 1 else 0
			end

			if flag then
				sum += v
				byId[id] = item
			end
		end

		if next(byId) then
			object:dispatch(AddUsers(byId))
		end

		if not FFlagRemoveUnusedFriendCountRoduxSlice and sum ~= 0 then
			local friendCount = object:getState().FriendCount
			object:dispatch(setFriendCount(friendCount + sum))
		end
	end
end