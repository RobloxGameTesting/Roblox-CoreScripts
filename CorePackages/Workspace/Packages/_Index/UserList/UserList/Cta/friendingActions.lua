local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local DataHydration = require(parent.DataHydration)
local ProfileCTAStore = DataHydration.Profile.ProfileCTAStore
local Requests = DataHydration.Friends.Requests
local FriendsStore = DataHydration.Friends.FriendsStore
local friendsStoreChallengeNetwork = require(UserList.Networking.friendsStoreChallengeNetwork)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local FriendingErrorCodes = require(script.Parent.FriendingErrorCodes)

local iconsactionsfriendsfriendAdd = Images["icons/actions/friends/friendAdd"]

local _ = {
	BAD_REQUEST = 400,
	UNAUTHORIZED = 401,
	FORBIDDEN = 403,
	TOO_MANY_REQUESTS = 429,
}

local function refreshCTA(targetUserId: string) -- 3 equivalent calls inferred from this helper
	local profileCTAStore = ProfileCTAStore.get()
	profileCTAStore.getCTA(targetUserId, true)
end

local function getErrorToastMessage(localized, statusCode: number?, firstErrorCode: number?)
	if statusCode == 400 then
		return ({
			[FriendingErrorCodes.INVALID_TARGET_USER] = localized.invalidTargetUserError,
			[FriendingErrorCodes.ALREADY_FRIEND] = localized.alreadyFriendError,
			[FriendingErrorCodes.MAX_FRIENDS] = localized.maxFriendsError,
			[FriendingErrorCodes.INVALID_NICKNAME] = localized.invalidNicknameError,
		})[firstErrorCode]
	elseif statusCode == 401 then
		return ({ [FriendingErrorCodes.UNAUTHORIZED] = localized.unauthorizedError })[firstErrorCode]
	elseif statusCode == 403 then
		return ({
			[FriendingErrorCodes.USER_BANNED] = localized.userBannedError,
			[FriendingErrorCodes.USER_BLOCKED] = localized.userBlockedError,
			[FriendingErrorCodes.USER_NOT_PASSED_CAPTCHA] = localized.userNotPassedCaptchaError,
		})[firstErrorCode]
	elseif statusCode == 429 then
		return ({ [FriendingErrorCodes.TOO_MANY_REQUESTS] = localized.tooManyRequestsError })[firstErrorCode]
	end
	return nil
end

local function showErrorToast(dispatch, localized, p)
	local statusCode = if type(p) == "table" then p.statusCode else nil
	local firstErrorCode = if type(p) == "table" then p.firstErrorCode else nil
	local errorToastMessage = getErrorToastMessage(localized, statusCode, firstErrorCode)
		or localized.defaultFriendingError

	dispatch(setCurrentToastMessage({
		toastMessage = errorToastMessage,
		isLocalized = true,
	}))
end

local function executeAddFriend(data)
	return Requests.RequestFriendshipFromUserId(
		data.targetUserId,
		data.friendshipOriginSourceType,
		friendsStoreChallengeNetwork
	)
		:andThen(function()
			refreshCTA(data.targetUserId) -- inferred equivalent call
			data.dispatch(setCurrentToastMessage({
				toastMessage = data.localized.friendRequestSent,
				toastIcon = iconsactionsfriendsfriendAdd,
				isLocalized = true,
			}))
		end)
		:catch(function(err)
			showErrorToast(data.dispatch, data.localized, err)
		end)
end

local function executeAcceptFriendRequest(data)
	return FriendsStore.get().AcceptFriendRequest(data.targetUserId)
		:andThen(function()
			refreshCTA(data.targetUserId) -- inferred equivalent call
			data.dispatch(setCurrentToastMessage({
				toastMessage = data.localized.friendAdded,
				toastIcon = iconsactionsfriendsfriendAdd,
				isLocalized = true,
			}))
		end)
		:catch(function(err)
			showErrorToast(data.dispatch, data.localized, err)
		end)
end

local function executeDeclineFriendRequest(data)
	return FriendsStore.get().DeclineFriendRequest(data.targetUserId)
		:andThen(function()
			refreshCTA(data.targetUserId) -- inferred equivalent call
		end)
		:catch(function(err)
			showErrorToast(data.dispatch, data.localized, err)
		end)
end

return {
	FRIEND_ADD_ICON = iconsactionsfriendsfriendAdd,
	refreshCTA = refreshCTA,
	getErrorToastMessage = getErrorToastMessage,
	executeAddFriend = executeAddFriend,
	executeAcceptFriendRequest = executeAcceptFriendRequest,
	executeDeclineFriendRequest = executeDeclineFriendRequest,
}