local HttpService = game:GetService("HttpService")

local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local DataHydration = require(parent.DataHydration)
local ProfileCTAStore = DataHydration.Profile.ProfileCTAStore
local friendsStoreChallengeNetwork = require(SocialTabsPage.Networking.friendsStoreChallengeNetwork)
local friendsStore = DataHydration.Friends.FriendsStore.get()

local FriendingErrorCodes = require(SocialTabsPage.Enums.FriendingErrorCodes)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local iconsactionsfriendsfriendAdd = Images["icons/actions/friends/friendAdd"]

local _ = {
	BAD_REQUEST = 400,
	UNAUTHORIZED = 401,
	FORBIDDEN = 403,
	TOO_MANY_REQUESTS = 429,
}

local function refreshCTA(targetUserId: string) -- 2 equivalent calls inferred from this helper
	local profileCTAStore = ProfileCTAStore.get()
	profileCTAStore.getCTA(targetUserId, true)
end

local function getErrorToastMessage(localized, statusCode: number?, code: number?)
	if statusCode == 400 then
		return ({
			[FriendingErrorCodes.INVALID_TARGET_USER] = localized.invalidTargetUserError,
			[FriendingErrorCodes.ALREADY_FRIEND] = localized.alreadyFriendError,
			[FriendingErrorCodes.MAX_FRIENDS] = localized.maxFriendsError,
			[FriendingErrorCodes.INVALID_NICKNAME] = localized.invalidNicknameError,
		})[code]
	elseif statusCode == 401 then
		return ({ [FriendingErrorCodes.UNAUTHORIZED] = localized.unauthorizedError })[code]
	elseif statusCode == 403 then
		return ({
			[FriendingErrorCodes.USER_BANNED] = localized.userBannedError,
			[FriendingErrorCodes.USER_BLOCKED] = localized.userBlockedError,
			[FriendingErrorCodes.USER_NOT_PASSED_CAPTCHA] = localized.userNotPassedCaptchaError,
		})[code]
	elseif statusCode == 429 then
		return ({ [FriendingErrorCodes.TOO_MANY_REQUESTS] = localized.tooManyRequestsError })[code]
	end
	return nil
end

local function showErrorToast(dispatch, localized, p)
	local toastMessage = localized.defaultFriendingError

	if p ~= nil then
		local statusCode = p.StatusCode
		local success, result = pcall(function()
			return if p.Body then HttpService:JSONDecode(p.Body) else nil
		end)

		local code
		if success and result and result.errors and result.errors[1] and result.errors[1].code then
			code = result.errors[1].code
		end

		toastMessage = getErrorToastMessage(localized, statusCode, code) or toastMessage
	end

	dispatch(setCurrentToastMessage({
		toastMessage = toastMessage,
		isLocalized = true,
	}))
end

local function executeAddFriend(data)
	local friendship = friendsStore.RequestFriendship(
		data.targetUserId,
		data.friendshipOriginSourceType,
		nil,
		friendsStoreChallengeNetwork
	)

	return friendship:andThen(function()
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
	local acceptFriendRequest = friendsStore.AcceptFriendRequest(data.targetUserId)

	return acceptFriendRequest:andThen(function()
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

return {
	executeAddFriend = executeAddFriend,
	executeAcceptFriendRequest = executeAcceptFriendRequest,
}