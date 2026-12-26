local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useNavigation = require(parent.Navigation).useNavigation
local EnumScreens = require(AppChat.EnumScreens)
local SocialLibraries = require(AppChat.SocialLibraries)
local TestStyle = SocialLibraries.Components.TestStyle
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local getConversationTitle = require(AppChat.Conversations.getConversationTitle)

local usePageTracker = require(parent.PageLoadTracker).usePageTracker
local FFlagLuaAppEnableChatMilestones = require(parent.SharedFlags).FFlagLuaAppEnableChatMilestones
local FFlagLuaAppEnablePageLoadTracker = require(parent.SharedFlags).FFlagLuaAppEnablePageLoadTracker
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local useIsRobloxSubscriber = require(parent.UserProfiles).Hooks.useIsRobloxSubscriber
local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)
local useConversationAvatarPresenceImage = require(AppChat.Hooks.useConversationAvatarPresenceImage)
local PresenceBubbleCellStyled = require(script.Parent.PresenceBubbleCellStyled)
local FFlagAppChatServerSideConversationSearch = require(AppChat.Flags.FFlagAppChatServerSideConversationSearch)

local v = {
	messageUnavailableKey = "Feature.Chat.Message.MessageUnavailable",
	boldTitle = true,
	childWidth = 0,
	isLoading = false,
	Size = UDim2.new(1, 0, 1, 0),
	hideLeftAvatarPadding = false,
	style = Cryo.Dictionary.join(TestStyle, {
		Tokens = {
			Color = { None = {} },
		},
	}),
}

local function ConversationCell(p)
	local joined = Cryo.Dictionary.join(v, p)
	local conversation = joined.conversation

	local isUserPending = useIsUserPending(conversation or {})
	local isInExperience = useIsInExperience()

	local getOneToOneFriendIdFromConversationId = useGetOneToOneFriendIdFromConversationId(
		conversation and conversation.id
	)
	local getOneToOneFriendIdFromConversationId2
	if FFlagEnableBlackbirdCheck then
		getOneToOneFriendIdFromConversationId2 = getOneToOneFriendIdFromConversationId
	end

	local isRobloxSubscriber = useIsRobloxSubscriber(getOneToOneFriendIdFromConversationId2)
	local avatarCirclePresenceImage = useConversationAvatarPresenceImage(getOneToOneFriendIdFromConversationId)

	local lastInputMode = FocusNavigationUtils.useLastInputMode()
	local navigation = useNavigation()
	local pageTracker
	if FFlagLuaAppEnablePageLoadTracker and FFlagLuaAppEnableChatMilestones then
		pageTracker = usePageTracker()
	end

	React.useEffect(function()
		if FFlagLuaAppEnablePageLoadTracker and FFlagLuaAppEnableChatMilestones and not isInExperience then
			pageTracker:sendMilestone("main_cta_interactable")
		end
	end, {})

	local hasOnActivated = FFlagAppChatServerSideConversationSearch
		and joined.conversation.isSearchResult == true
		and joined.onActivated ~= nil

	local onActivated = React.useCallback(function()
		if lastInputMode == "Focus" and navigation and not hasOnActivated then
			navigation.navigate(EnumScreens.ChatConversation, {
				conversationId = joined.conversation.id,
				navigatedWithFocus = true,
			})
		elseif joined.onActivated then
			joined.onActivated(joined.conversation)
		end
	end, {
		joined.onActivated,
		joined.conversation,
		lastInputMode,
		navigation,
		hasOnActivated,
	})

	local conversationTitle = getConversationTitle(conversation)
	local parts = joined.subTitleText and joined.subTitleText:split("\n")
	local subTitleText = parts and parts[1] or ""

	local localization = useLocalization({ subTitleText = joined.messageUnavailableKey })

	if isUserPending then
		subTitleText = localization.subTitleText
	end

	return React.createElement(PresenceBubbleCellStyled, {
		boldTitle = joined.boldTitle,
		style = joined.style,
		childWidth = joined.childWidth,
		onActivated = onActivated,
		onCircleActivated = joined.onCircleActivated,
		subTitleText = subTitleText,
		subTitleTimestamp = joined.subTitleTimestamp,
		subTitleIcon = isUserPending and Images["icons/status/private_small"] or nil,
		secondaryTitleText = joined.secondaryTitleText,
		testId = if FFlagDebugAppChatEnableDomLocators then joined.testId else nil,
		Size = joined.Size,
		isLoading = joined.isLoading,

		avatarCirclePresenceImage = avatarCirclePresenceImage,
		titleText = conversationTitle,
		thumbnails = conversation.thumbnails,
		conversationId = conversation.id,

		participants = if FFlagAppChatServerSideConversationSearch and conversation.isSearchResult
			then conversation.participants
			else nil,

		hideLeftAvatarPadding = joined.hideLeftAvatarPadding,
		paddingLeft = joined.paddingLeft,
		paddingRight = joined.paddingRight,
		isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
	}, joined.children or {})
end

return React.memo(ConversationCell)