local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)
local ChatTopBarBase = require(script.Parent.ChatTopBarBase)
local createBackFunc = require(script.Parent.createBackFunc)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local HeaderBarTitleLeftAligned = require(AppChat.Components.ChatConversation.HeaderBarTitleLeftAligned)
local useChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext).useChatPlacementContext

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SignalsReact = require(parent.SignalsReact)
local AppHeaderBar = require(parent.AppHeaderBar)

local SquadJoinButton = require(parent.Squads.SquadJoinButton)
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum
local SquadComponentAccessWrapper = require(parent.Squads.SquadComponentAccessWrapper)

local SharedFlags = require(parent.SharedFlags)
local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV
local FFlagFriendsCallingAlwaysShowCallButton = SharedFlags.FFlagFriendsCallingAlwaysShowCallButton
local FFlagFriendsCallingDebugTraceLua = require(parent.FriendsCalling.FFlagFriendsCallingDebugTraceLua)
local FFlagFriendsCallingBugBashReportInChat = require(parent.FriendsCalling.FFlagFriendsCallingBugBashReportInChat)

local BugBashReportButton =
	if FFlagFriendsCallingBugBashReportInChat then require(parent.FriendsCalling.BugBashReportButton) else nil

local FriendsCallingTelemetrySurface = require(parent.FriendsCalling.FriendsCallingTelemetrySurface)

local useIsCallButtonEligible =
	if FFlagFriendsCallingClientGate_DEV then require(AppChat.Hooks.useIsCallButtonEligible) else nil

local useIsCallButtonDisabled =
	if FFlagFriendsCallingClientGate_DEV then require(parent.FriendsCalling.useIsCallButtonDisabled) else nil

local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled

local startConversationCall =
	if FFlagFriendsCallingClientGate_DEV then require(AppChat.Utils.startConversationCall) else nil

local useSignalState = SignalsReact.useSignalState

local function noOp()
	return nil
end

local function ChatConversationTopBar(props)
	local screenName = props.screenName
	local navigation = props.navigation

	local topBarStore = GetTopBarStore(false)
	local screenTopBar = topBarStore.getScreenTopBar(screenName)
	local signalState = useSignalState(screenTopBar)

	local headerText = signalState.headerText or {}
	local backButtonEnabled = signalState.backButtonEnabled
	local isRoot = signalState.isRoot
	local conversationId = signalState.conversationId

	local isCallButtonEligible = if FFlagFriendsCallingClientGate_DEV and useIsCallButtonEligible
		then useIsCallButtonEligible(conversationId)
		else false

	local isDisabled = if FFlagFriendsCallingClientGate_DEV then useIsCallButtonDisabled() else false
	local navigateToChatDetails = signalState.navigateToChatDetails
	local rightPaddingOverride = signalState.rightPaddingOverride
	local chatPlacementContext = useChatPlacementContext()
	local localization = useLocalization({
		headerText = headerText.shouldLocalize and headerText.raw or nil,
	})

	local screenProps = navigation.getScreenProps("navigateToRootStack", nil)
	local makeBackButton = AppHeaderBar.makeBackButton

	local backFunc = createBackFunc({
		navigation = navigation,
		navigateToRootStack = screenProps,
		isRoot = isRoot,
	})

	local backButton = if backButtonEnabled then makeBackButton(backFunc) else nil

	local onActivated = if startConversationCall ~= nil
		then React.useCallback(function()
			if conversationId == nil then
				return
			end
			startConversationCall(
				conversationId,
				if FFlagFriendsCallingDebugTraceLua then FriendsCallingTelemetrySurface.ChatConversationTopBar else nil
			)
		end, { conversationId })
		else nil

	local v = FFlagFriendsCallingClientGate_DEV
		and conversationId ~= nil
		and (isCallButtonEligible or FFlagFriendsCallingAlwaysShowCallButton)

	local v2 = not FFlagFriendsCallingClientGate_DEV and GetFFlagIsSquadEnabled() and conversationId ~= nil

	local renderRight = if v and onActivated then function()
			return React.createElement(
				Foundation.View,
				{
					tag = FFlagFriendsCallingBugBashReportInChat
						and "row align-x-right align-y-center gap-xsmall auto-xy"
						or "row align-x-right align-y-center auto-xy",
				},
				{
					CallButton = React.createElement(Foundation.IconButton, {
						icon = Foundation.Enums.IconName.Phone,
						isCircular = true,
						size = Foundation.Enums.InputSize.Medium,
						onActivated = onActivated,
						isDisabled = isDisabled or FFlagFriendsCallingAlwaysShowCallButton and not isCallButtonEligible,
						testId = if FFlagDebugAppChatEnableDomLocators
							then DomLocators.chatConversationTopBarButton("call")
							else nil,

						LayoutOrder = if FFlagFriendsCallingBugBashReportInChat then 1 else nil,
					}),
					BugBashReport = if FFlagFriendsCallingBugBashReportInChat and BugBashReportButton
						then React.createElement(BugBashReportButton, { LayoutOrder = 2 })
						else nil,
				}
			)
		end
		elseif v2 then function()
			return React.createElement(
				Foundation.View,
				{ tag = "row align-x-right auto-xy" },
				{
					GroupUpButton = React.createElement(
						SquadComponentAccessWrapper,
						{ parentChannelId = conversationId },
						React.createElement(SquadJoinButton, {
							conversationId = conversationId,
							isFullWidth = false,
							isInCard = false,
							layoutOrder = 0,
							onActivated = function()
								navigation.navigate(EnumScreens.SquadLobby, { conversationId = conversationId })
							end,
							shouldAnimate = true,
							shouldShowSignifier = true,
							squadButtonSource = SquadButtonSourceEnum.ChatConversationScreen,
							squadLocation = chatPlacementContext.chatPlacement,
						})
					),
				}
			)
		end
		else nil

	local function renderCenter()
		local titleText = headerText.shouldLocalize and localization.headerText or headerText.raw or ""
		return React.createElement(HeaderBarTitleLeftAligned, {
			renderLeft = backButton,
			renderRight = renderRight,
			titleText = titleText,
			conversationId = conversationId or "",
			navigateToChatDetails = navigateToChatDetails or function() end,
			ignoreRightMargin = rightPaddingOverride ~= nil,
		})
	end

	return React.createElement(ChatTopBarBase, {
		screenName = screenName,
		navigation = navigation,
		renderLeft = noOp,
		renderCenter = renderCenter,
	})
end

return ChatConversationTopBar