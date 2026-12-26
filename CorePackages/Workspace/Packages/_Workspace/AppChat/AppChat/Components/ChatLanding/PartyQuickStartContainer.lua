local HttpService = game:GetService("HttpService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local EventNames = require(AppChat.Analytics.EventNames)
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local useChatPlacementContext = ChatPlacementContext.useChatPlacementContext

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation

local Images = UIBlox.App.ImageSet.Images
local IconName = Foundation.Enums.IconName
local DomLocators = require(AppChat.Utils.DomLocators)

local CustomConversationListEntry = require(script.Parent.CustomConversationListEntry)
local CustomConversationListRow = require(script.Parent.CustomConversationListRow.CustomConversationListRow)

local FFlagAppChatUseFoundationCustomConversationListRow = require(AppChat.Flags.FFlagAppChatUseFoundationCustomConversationListRow)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

local EnumScreens = require(AppChat.EnumScreens)

local placeId = if game.PlaceId > 0 then tostring(game.PlaceId) else nil
local gameId = if game.GameId > 0 then tostring(game.GameId) else nil

function PartyQuickStartContainer(props)
	local analytics = useAnalytics()
	local chatPlacementContext = useChatPlacementContext()
	local navigation = useNavigation()
	local localization = useLocalization({
		titleText = "Feature.Squads.Label.StartParty",
		subTitleText = "Feature.Squads.Label.JoinExperiencesTogether",
	})

	local onActivated = React.useCallback(function()
		local partyAttemptId = HttpService:GenerateGUID(false)
		analytics.fireAnalyticsEvent(EventNames.ChatLandingPartyQuickStartButtonClicked, {
			clickLocation = chatPlacementContext.chatPlacement,
			partyAttemptId = partyAttemptId,
			placeId = placeId,
			universeId = gameId,
		})

		navigation.navigate(EnumScreens.QuickStartSquadInviteFriends, {
			partyAttemptId = partyAttemptId,
		})
	end, { analytics, navigation, chatPlacementContext.chatPlacement })

	local testId
	if FFlagDebugAppChatEnableDomLocators then
		testId = DomLocators.chatLandingConversationListHeader("startParty")
	end

	if FFlagAppChatUseFoundationCustomConversationListRow then
		return React.createElement(CustomConversationListRow, {
			entryHeight = props.entryHeight,
			entryIcon = IconName.PersonPlay,
			onActivated = onActivated,
			titleText = localization.titleText,
			subTitleText = localization.subTitleText,
			testId = testId,
		})
	end

	return React.createElement(CustomConversationListEntry, {
		entryHeight = props.entryHeight,
		entryIcon = Images["icons/actions/friends/friendsplaying"],
		onActivated = onActivated,
		titleText = localization.titleText,
		subTitleText = localization.subTitleText,
		testId = testId,
	})
end

return PartyQuickStartContainer