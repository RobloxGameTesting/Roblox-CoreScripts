local GuiService = game:GetService("GuiService")

local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local RoactUtils = require(parent.RoactUtils)
local Localization = require(parent.Localization)
local SocialCommon = require(parent.SocialCommon)
local Enums = require(UserList.Common.Enums)

local EnteredChatFromEntryPoint = SocialCommon.Actions.EnteredChatFromEntryPoint

local FFlagUserListCtaAnalyticsEnabled = require(parent.SharedFlags).FFlagUserListCtaAnalyticsEnabled
local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)
local reportCtaActivated = require(UserList.Analytics.reportCtaActivated)
local FFlagUserListRowViewCta = require(UserList.Flags.FFlagUserListRowViewCta)
local useEntitySelectionHandler = require(UserList.Hooks.useEntitySelectionHandler)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local ButtonTypes = Enums.ButtonTypes

local TextKeys = require(UserList.Common.TextKeys)
local Types = require(UserList.Common.Types)
local friendingActions = require(UserList.Cta.friendingActions)
local useFriendingHandlers = require(UserList.Hooks.useFriendingHandlers)
local FFlagUserListClientRowProps = require(parent.SharedFlags).FFlagUserListClientRowProps
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local notificationTypeList = GuiService:GetNotificationTypeList()

local function useCtaActionHandlers(data)
	local dispatch = useDispatch()
	local ref = React.useRef({})

	local localized = useLocalization({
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
	})

	local friendshipOriginSourceType = if data then data.friendshipOriginSourceType else nil

	local chatEntryPoint = if data then data.chatEntryPoint else nil

	local onCtaActivated
	if FFlagUserListCtaAnalyticsEnabled and not FFlagUserRowCtaAnalytics then
		onCtaActivated = if data then data.onCtaActivated else nil
	end

	local analytics
	if FFlagUserListCanonicalCtaAnalytics then
		analytics = if data then data.analytics else nil
	end

	local entitySelectionHandler
	if FFlagUserListRowViewCta then
		local result = React.useMemo(function()
			return { friendshipOriginSourceType = friendshipOriginSourceType }
		end, { friendshipOriginSourceType or false })
		entitySelectionHandler = useEntitySelectionHandler(nil, result)
	end

	local friendingHandlers
	if FFlagUserListClientRowProps then
		local showToast = React.useCallback(function(toastMessage: string, flag: boolean)
			dispatch(setCurrentToastMessage({
				toastMessage = toastMessage,
				toastIcon = if flag then nil else friendingActions.FRIEND_ADD_ICON,
				isLocalized = true,
			}))
		end, { dispatch })
		friendingHandlers = useFriendingHandlers({
			showToast = showToast,
			friendshipOriginSourceType = friendshipOriginSourceType,
		})
	end

	return React.useMemo(
		function()
			return {
				[ButtonTypes.Chat] = function(userId: string, p: number?)
					if FFlagUserListCtaAnalyticsEnabled and onCtaActivated ~= nil then
						onCtaActivated({ buttonType = ButtonTypes.Chat, userId = userId })
					end
					if FFlagUserListCanonicalCtaAnalytics and not FFlagUserRowCtaAnalytics then
						reportCtaActivated(analytics, ButtonTypes.Chat, userId, p)
					end

					if chatEntryPoint ~= nil then
						dispatch(EnteredChatFromEntryPoint(chatEntryPoint))
					end
					GuiService:BroadcastNotification(userId, notificationTypeList.LAUNCH_CONVERSATION)
				end,

				[ButtonTypes.Add] = function(key: string, p: number?)
					if ref.current[key] then
						return
					end
					ref.current[key] = true
					if FFlagUserListCtaAnalyticsEnabled and onCtaActivated ~= nil then
						onCtaActivated({ buttonType = ButtonTypes.Add, userId = key })
					end
					if FFlagUserListCanonicalCtaAnalytics and not FFlagUserRowCtaAnalytics then
						reportCtaActivated(analytics, ButtonTypes.Add, key, p)
					end
					if FFlagUserListClientRowProps then
						friendingHandlers[ButtonTypes.Add](key, function()
							friendingActions.refreshCTA(key)
						end)
							:finally(function()
								ref.current[key] = nil
							end)
					else
						friendingActions.executeAddFriend({
							dispatch = dispatch,
							targetUserId = key,
							friendshipOriginSourceType = friendshipOriginSourceType,
							localized = localized,
						}):finally(function()
							ref.current[key] = nil
						end)
					end
				end,

				[ButtonTypes.Accept] = function(key: string, p: number?)
					if ref.current[key] then
						return
					end
					ref.current[key] = true
					if FFlagUserListCtaAnalyticsEnabled and onCtaActivated ~= nil then
						onCtaActivated({ buttonType = ButtonTypes.Accept, userId = key })
					end
					if FFlagUserListCanonicalCtaAnalytics and not FFlagUserRowCtaAnalytics then
						reportCtaActivated(analytics, ButtonTypes.Accept, key, p)
					end
					if FFlagUserListClientRowProps then
						friendingHandlers[ButtonTypes.Accept](key, function()
							friendingActions.refreshCTA(key)
						end)
							:finally(function()
								ref.current[key] = nil
							end)
					else
						friendingActions.executeAcceptFriendRequest({
							dispatch = dispatch,
							targetUserId = key,
							localized = localized,
						}):finally(function()
							ref.current[key] = nil
						end)
					end
				end,

				[ButtonTypes.Dismiss] = function(key: string, p: number?)
					if ref.current[key] then
						return
					end
					ref.current[key] = true
					if FFlagUserListCtaAnalyticsEnabled and onCtaActivated ~= nil then
						onCtaActivated({ buttonType = ButtonTypes.Dismiss, userId = key })
					end
					if FFlagUserListCanonicalCtaAnalytics and not FFlagUserRowCtaAnalytics then
						reportCtaActivated(analytics, ButtonTypes.Dismiss, key, p)
					end
					if FFlagUserListClientRowProps then
						friendingHandlers[ButtonTypes.Dismiss](key, function()
							friendingActions.refreshCTA(key)
						end)
							:finally(function()
								ref.current[key] = nil
							end)
					else
						friendingActions.executeDeclineFriendRequest({
							dispatch = dispatch,
							targetUserId = key,
							localized = localized,
						}):finally(function()
							ref.current[key] = nil
						end)
					end
				end,

				[ButtonTypes.View] = if FFlagUserListRowViewCta
					then function(userId: string, p: number?)
						if FFlagUserListCtaAnalyticsEnabled and onCtaActivated ~= nil then
							onCtaActivated({ buttonType = ButtonTypes.View, userId = userId })
						end
						if FFlagUserListCanonicalCtaAnalytics and not FFlagUserRowCtaAnalytics then
							reportCtaActivated(analytics, ButtonTypes.View, userId, p)
						end
						entitySelectionHandler(userId, Enums.EntityType.User)
					end
					else nil,
			}
		end,
		{
			dispatch,
			localized,
			friendshipOriginSourceType,
			onCtaActivated,
			chatEntryPoint,
			analytics,
			entitySelectionHandler,
			friendingHandlers,
		}
	)
end

return useCtaActionHandlers