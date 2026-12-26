local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)
local OsaContextCardOneToOne = require(AppChat.Components.ChatConversation.ConversationCards.OsaContextCardOneToOne)
local getThumbnailsForUserIds = require(AppChat.Users.getThumbnailsForUserIds)
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local AppChatNetworking = require(parent.AppChatNetworking)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local RoduxNetworking = require(AppChat.Http.RoduxNetworking)
local result = require(AppChat.Logger):new(script.Name)

local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch
local useProfileName = require(AppChat.Hooks.useProfileName)
local DataStatus = require(parent.DataHydration).DataStatus
local getCombinedNameFromId = UserProfiles.Selectors.getCombinedNameFromId
local getUsernameFromId = UserProfiles.Selectors.getUsernameFromId
local api = AppChatNetworking.rodux.GetConversationDetails.API

local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)
local useIsGuiInChatVisible = require(AppChat.Hooks.useIsGuiInChatVisible)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)

local useRecordModalSequenceResponseForConversation = require(AppChat.Hooks.useRecordModalSequenceResponseForConversation)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useIsChatUserMessagesEnabled = require(AppChat.Hooks.useIsChatUserMessagesEnabled)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber

local function fn(p)
	local dispatch = useDispatch()
	local userId = useGetOneToOneFriendIdFromConversationId(p.conversationId) or ""
	local chatPagePadding = useChatPagePadding()
	local padding = React.useMemo(function()
		return {
			left = UDim.new(0, chatPagePadding.left),
			right = UDim.new(0, chatPagePadding.right),
		}
	end, { chatPagePadding.left, chatPagePadding.right })

	local isChatUserMessagesEnabled = useIsChatUserMessagesEnabled()

	local isRobloxSubscriber = useIsRobloxSubscriber(if FFlagEnableBlackbirdCheck and userId ~= "" then userId else nil)

	local userProfilesFetch, profileName
	if FFlagAppChatUseUserProfileHydration then
		profileName = useProfileName(userId)
	else
		userProfilesFetch = useUserProfilesFetch({
			userIds = { userId },
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
			overrideRetryCount = 4,
		})
	end

	local state, setState = React.useState(false)

	local recordModalSequenceResponseForConversation = useRecordModalSequenceResponseForConversation(p.conversationId)

	local onAvatarActivated = React.useCallback(function()
		if p.openViewProfile then
			p.openViewProfile(userId)
		end
	end, { userId })

	local getConversationFromId = useGetConversationFromId(p.conversationId)

	local isUnacknowledged = getConversationFromId
		and getConversationFromId.osaAcknowledgementStatus == AppChatNetworking.Constants.OsaAcknowledgementStatusResponse.Unacknowledged

	local ref = React.useRef(nil)
	local isGuiInChatVisible = useIsGuiInChatVisible(ref, { ref.current })
	local isGuiInChatVisible2 = if isUnacknowledged then isGuiInChatVisible else false

	local result2 = useSelector(function(p2)
		return AppChatNetworking.rodux.RecordModalSequenceResponse.getStatus(p2, p.conversationId)
	end)

	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(nil)

	React.useEffect(
		function()
			if
				isUnacknowledged
				and isGuiInChatVisible2
				and result2 ~= RoduxNetworking.Enum.NetworkStatus.Fetching
				and not state
				and recordModalSequenceResponseForConversation
			then
				recordModalSequenceResponseForConversation(
					"record_has_seen",
					"conversation_inline_top_modal",
					nil,
					"OsaContextCard"
				)
					:andThen(function()
						setState(true)
						if getConversationFromId and getConversationFromId.source ~= "friends" then
							dispatch(api(p.conversationId))
						end
					end)
					:catch(function(err)
						result:error(
							"Error in OsaContextCardOneToOneContainer -> recordModalSequenceResponseForConversation -> record_has_seen: "
								.. tostring(err)
						)
					end)
			end
		end,
		{
			isUnacknowledged,
			isGuiInChatVisible2,
			result2,
			recordModalSequenceResponseForConversation,
			state,
			dispatch,
			p.conversationId,
		}
	)

	React.useEffect(function()
		if not FFlagAppChatUseUserProfileHydration and userProfilesFetch.data and userId then
			local username = getUsernameFromId(userProfilesFetch.data, userId)
			setState2(if username then "@" .. username else nil)
			setState3(getCombinedNameFromId(userProfilesFetch.data, userId))
		end
	end, { userId, if FFlagAppChatUseUserProfileHydration then nil else userProfilesFetch.data })

	local avatarThumbnail = React.useMemo(function()
		return getThumbnailsForUserIds({ userId })[1]
	end, { userId })

	return React.createElement(Foundation.View, {
		tag = "col size-full-0 auto-y align-x-center padding-top-xxlarge padding-bottom-large",
		padding = padding,
	}, {
		OsaContextCardOneToOne = React.createElement(OsaContextCardOneToOne, {
			displayName = if FFlagAppChatUseUserProfileHydration then profileName.combinedName else state3,
			username = if FFlagAppChatUseUserProfileHydration
				then (if profileName.username then "@" .. profileName.username else nil)
				else state2,

			avatarThumbnail = avatarThumbnail,
			onAvatarActivated = onAvatarActivated,
			hasError = if FFlagAppChatUseUserProfileHydration then profileName.status == DataStatus.Failed
				elseif userProfilesFetch.error then true
				else false,

			isChatUserMessagesEnabled = isChatUserMessagesEnabled,
			ref = ref,
			userId = userId,
			isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
		}),
	})
end

return React.memo(fn)