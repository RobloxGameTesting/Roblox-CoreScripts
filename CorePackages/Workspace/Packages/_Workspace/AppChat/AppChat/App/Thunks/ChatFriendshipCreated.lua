local UserService = game:GetService("UserService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Promise = require(parent.Promise)
local UserLib = require(parent.UserLib)

local USER_CAROUSEL_HEAD_SHOT = UserLib.Utils.AvatarThumbnailRequests.USER_CAROUSEL_HEAD_SHOT

local getConversationMetadata = AppChatNetworking.rodux.GetConversationMetadata
local PreloadUsersThumbnail = UserLib.Thunks.PreloadUsersThumbnail
local UpdateUsers = UserLib.Thunks.UpdateUsers
local UserModel = UserLib.Models.UserModel

local function AddNewFriend(object, id: string, p)
	local userService = p and p.UserService or UserService

	local success, result = pcall(function()
		return userService:GetUserInfosByUserIdsAsync({ tonumber(id) })[1]
	end)

	if not success then
		return
	end

	if not result or not result.Username or not result.DisplayName then
		return
	end

	local userModel = UserModel.fromDataTable({
		id = id,
		isFriend = true,
		friendRank = 0,
		name = result.Username,
		displayName = result.DisplayName,
		hasVerifiedBadge = result.HasVerifiedBadge,
	})

	object:dispatch(UpdateUsers({ userModel }))

	local list = { id }

	local result2 = object:dispatch(PreloadUsersThumbnail(list, USER_CAROUSEL_HEAD_SHOT, nil))

	local list2 = { result2 }

	object:dispatch(getConversationMetadata.API())

	Promise.all(list2)
end

return function(id: string)
	return function(object, p)
		AddNewFriend(object, id, p)
	end
end