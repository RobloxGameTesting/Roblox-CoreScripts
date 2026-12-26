local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local DataHydration = require(parent.DataHydration)
local Enums = require(UserList.Common.Enums)
local TextKeys = require(UserList.Common.TextKeys)
local friendingActions = require(UserList.Cta.friendingActions)
local friendsStoreChallengeNetwork = require(UserList.Networking.friendsStoreChallengeNetwork)

local Requests = DataHydration.Friends.Requests
local FriendsStore = DataHydration.Friends.FriendsStore
local ButtonTypes = Enums.ButtonTypes
local useLocalization = Localization.Hooks.useLocalization

local function useFriendingHandlers(p)
	local localization = useLocalization({
		friendRequestSent = TextKeys.FriendRequestSent,
		friendAdded = TextKeys.FriendAdded,
		invalidTargetUserError = TextKeys.InvalidTargetUserError,
		alreadyFriendError = TextKeys.AlreadyFriendError,
		maxFriendsError = TextKeys.MaxFriendsError,
		invalidNicknameError = TextKeys.InvalidNicknameError,
		unauthorizedError = TextKeys.UnauthorizedError,
		userBannedError = TextKeys.UserBannedError,
		userBlockedError = TextKeys.UserBlockedError,
		userNotPassedCaptchaError = TextKeys.UserNotPassedCaptchaError,
		tooManyRequestsError = TextKeys.TooManyRequestsError,
		defaultFriendingError = TextKeys.DefaultFriendingError,
		acceptOrDeclineError = TextKeys.SomethingIsWrong,
	})
	local showToast = p.showToast
	local friendshipOriginSourceType = p.friendshipOriginSourceType

	return React.useMemo(function()
		local function handleResult(object, p: string?, err: string, callback)
			return object:andThen(function()
				if p then
					showToast(p, false)
				end
				if callback then
					callback()
				end
			end, function(err2)
				local err3 = if type(err2) == "table" then err2 else {}
				local errorToastMessage = friendingActions.getErrorToastMessage(
					localization,
					err3.statusCode,
					err3.firstErrorCode
				) or err
				showToast(errorToastMessage, true)
			end)
		end

		return {
			[ButtonTypes.Add] = function(p: string, callback)
				local friendshipFromUserId = Requests.RequestFriendshipFromUserId(
					p,
					friendshipOriginSourceType,
					friendsStoreChallengeNetwork
				)
				return handleResult(
					friendshipFromUserId,
					localization.friendRequestSent,
					localization.defaultFriendingError,
					callback
				)
			end,
			[ButtonTypes.Accept] = function(p: string, callback)
				local acceptFriendRequest = FriendsStore.get().AcceptFriendRequest(p)
				return handleResult(
					acceptFriendRequest,
					localization.friendAdded,
					localization.acceptOrDeclineError,
					callback
				)
			end,
			[ButtonTypes.Dismiss] = function(p: string, callback)
				local declineFriendRequest = FriendsStore.get().DeclineFriendRequest(p)
				return handleResult(declineFriendRequest, nil, localization.acceptOrDeclineError, callback)
			end,
		}
	end, { localization, showToast, friendshipOriginSourceType })
end

return useFriendingHandlers