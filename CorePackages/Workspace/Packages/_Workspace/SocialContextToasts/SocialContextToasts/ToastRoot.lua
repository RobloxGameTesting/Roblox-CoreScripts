local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent
local ToastWrapper = require(SocialContextToasts.ToastWrapper)
local Hooks = require(parent.RoactUtils).Hooks
local useSelector = Hooks.RoactRodux.useSelector
local React = require(parent.React)
local ToastTypes = require(SocialContextToasts.Enums.ToastTypes)
local UIBlox = require(parent.UIBlox)
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Cryo = require(parent.Cryo)

local GetFFlagEnableReferredPlayerJoinRemoteEvent = require(parent.SharedFlags).GetFFlagEnableReferredPlayerJoinRemoteEvent

local function ToastRoot(props)
	local result = useSelector(function(p)
		return p.ToastContent
	end)

	local joined = Cryo.Dictionary.join(props.analyticsProps, { toastType = result.toastType })

	if result.toastType == ToastTypes.None then
		return nil
	elseif result.toastType == ToastTypes.YouJoinedFriends then
		local toastStrings
		local userList = result.userList
		if #userList == 1 then
			toastStrings = {
				label = { "Feature.SocialContextToast.Message.YouJoinedOneFriend", FRIEND_NAME = userList[1].name },
			}
		elseif #userList == 2 then
			toastStrings = {
				label = {
					"Feature.SocialContextToast.Message.YouJoinedTwoFriends",
					FRIEND_NAME_ONE = userList[1].name,
					FRIEND_NAME_TWO = userList[2].name,
				},
			}
		elseif #userList > 2 then
			toastStrings = {
				label = {
					"Feature.SocialContextToast.Message.YouJoinedManyFriends",
					FRIEND_NAME = userList[1].name,
					FRIEND_COUNT = #userList - 1,
				},
			}
		end
		local userIdList = {}
		for k, _ in userList do
			table.insert(userIdList, userList[k].userId)
		end
		return React.createElement(ToastWrapper, {
			toastStrings = toastStrings,
			userIdList = userIdList,
			analyticsProps = joined,
		})
	elseif result.toastType == ToastTypes.FriendJoinedYou then
		return React.createElement(ToastWrapper, {
			toastStrings = {
				label = { "Feature.SocialContextToast.Message.FriendJoinedYou", FRIEND_NAME = result.joinerName },
			},
			userIdList = { result.joinerUserId },
			analyticsProps = joined,
		})
	elseif result.toastType == ToastTypes.FriendInNonRootPlace then
		return React.createElement(ToastWrapper, {
			toastStrings = {
				label = {
					"Feature.SocialContextToast.Message.FriendInNonRootPlace",
					FRIEND_NAME = result.joinerName,
				},
			},
			userIdList = { result.joinerUserId },
			analyticsProps = joined,
		})
	elseif result.toastType == ToastTypes.FollowYourFriend then
		return React.createElement(ToastWrapper, {
			toastStrings = {
				label = {
					"Feature.SocialContextToast.Message.FollowedFriendInOtherUniverse",
					FRIEND_NAME = result.joinerName,
					EXPERIENCE_NAME = result.experienceName,
				},
				button = "Feature.SocialContextToast.Action.JoinFriend",
			},
			userIdList = { result.joinerUserId },
			onActivated = result.onActivated,
			buttonType = ButtonType.PrimaryContextual,
			analyticsProps = joined,
		})
	elseif result.toastType == ToastTypes.InviteBack then
		return React.createElement(ToastWrapper, {
			toastStrings = {
				label = {
					"Feature.SocialContextToast.Message.FollowedFriendNotInGame",
					FRIEND_NAME = result.joinerName,
				},
				button = "Feature.SocialContextToast.Action.InviteBack",
			},
			userIdList = { result.joinerUserId },
			onActivated = result.onActivated,
			areUsersActive = false,
			analyticsProps = joined,
		})
	elseif result.toastType == ToastTypes.InviteSuccess then
		return React.createElement(ToastWrapper, {
			toastStrings = { label = "Feature.SocialContextToast.Message.InvitationConfirmation" },
			analyticsProps = joined,
		})
	elseif result.toastType == ToastTypes.InviteFailure then
		return React.createElement(ToastWrapper, {
			toastStrings = { label = "Feature.SocialContextToast.Message.InvitationFailure" },
			analyticsProps = joined,
		})
	end
	if GetFFlagEnableReferredPlayerJoinRemoteEvent() and result.toastType == ToastTypes.InviteeJoinedYou then
		return React.createElement(ToastWrapper, {
			toastStrings = {
				label = {
					"Feature.SocialContextToast.Message.InviteeJoinedYou",
					INVITEE_NAME = result.joinerName,
				},
			},
			userIdList = { result.joinerUserId },
			analyticsProps = joined,
		})
	end

	return nil
end

return ToastRoot