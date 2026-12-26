local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local ArgCheck = require(parent.ArgCheck)
local Roact = require(parent.Roact)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local CreateNewChatContainer = require(script.Parent.CreateNewChatContainer)
local Logger = require(script.Parent.Logger)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagAppChatIxpScreenExposure = require(AppChat.Flags.FFlagAppChatIxpScreenExposure)

local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)

local CreateNewChatScreen = Roact.PureComponent:extend("CreateNewChatScreen")
CreateNewChatScreen.defaultProps = {}

local function getTabBarVisible(p) -- 1 equivalent call inferred from this helper
	local navigation = p and p.navigation
	return if navigation and navigation.getScreenProps then navigation.getScreenProps("wideMode", false) else false
end

function CreateNewChatScreen:navigationOptions()
	local tabBarVisible = getTabBarVisible(self) -- inferred equivalent call
	return { tabBarVisible = tabBarVisible }
end

function CreateNewChatScreen:init()
	if FFlagAppChatIxpScreenExposure then
		self.ixpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			"Party.ChatMembersPage"
		)
	else
		self.ixpSubscription = nil
	end

	function self.navigateToConversation(conversationId)
		local navigation = self.props.navigation
		Logger:info("Navigate To Conversation: {} from {screen}", conversationId)

		if navigation.getScreenProps("wideMode", false) then
			navigation.navigate(EnumScreens.ChatConversation, { conversationId = conversationId })
		else
			navigation.replace(EnumScreens.ChatConversation, { conversationId = conversationId })
		end
	end

	function self.navigateToToast(text)
		Logger:info("Navigate To Toast from {screen}")
		self.props.navigation.navigate(EnumScreens.RoactChatToast, text)
	end

	function self.setSystemButtonActivated(systemButtonActivated)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.CreateNewChat, {
			systemButtonActivated = systemButtonActivated,
		})
	end

	function self.setSystemButtonEnabled(systemButtonEnabled)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.CreateNewChat, {
			systemButtonEnabled = systemButtonEnabled,
		})
	end
end

function CreateNewChatScreen:render()
	local notNil = ArgCheck.isNotNil(self.props.navigation, "navigation in CreateNewChatScreen")

	return Roact.createElement(CreateNewChatContainer, {
		topBarHeight = notNil.getScreenProps("topBarHeight", 0),
		navigateToConversation = self.navigateToConversation,
		navigateToToast = self.navigateToToast,
		setSystemButtonActivated = self.setSystemButtonActivated,
		setSystemButtonEnabled = self.setSystemButtonEnabled,
	})
end

function CreateNewChatScreen:didMount()
	Logger:info("{screen} mounted")
	local topBarStore = GetTopBarStore(false)
	topBarStore.setScreenTopBar(EnumScreens.CreateNewChat, {
		headerText = {
			raw = if GetFFlagIsSquadEnabled()
				then UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() and "Feature.Chat.Title.NewChat" or "Feature.Chat.Heading.PartyWithFriends"
				else "Feature.Chat.Heading.ChatWithConnections",
			shouldLocalize = true,
		},
		backButtonEnabled = true,

		systemButtonText = GetFFlagIsSquadEnabled() and "Feature.Chat.Action.Create"
			or "Feature.Chat.Action.StartChatWithFriends",
	})

	self.setSystemButtonEnabled(false)
end

function CreateNewChatScreen:willUnmount()
	GetTopBarStore(false).clearScreenTopBar(EnumScreens.CreateNewChat)
	if self.ixpSubscription then
		self.ixpSubscription.remove()
	end
end

return CreateNewChatScreen