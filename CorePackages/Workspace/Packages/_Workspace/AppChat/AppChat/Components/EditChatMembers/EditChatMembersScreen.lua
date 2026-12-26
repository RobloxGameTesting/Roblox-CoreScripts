local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local ArgCheck = require(parent.ArgCheck)
local React = require(parent.React)
local Roact = require(parent.Roact)

local ParentContainerContext = require(AppChat.Contexts.ParentContainer.ParentContainerContext)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local FFlagAppChatIxpScreenExposure = require(AppChat.Flags.FFlagAppChatIxpScreenExposure)

local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)

local EditChatMembersContainer = require(script.Parent.EditChatMembersContainer)
local Logger = require(script.Parent.Logger)

local function renderContainer(
	p,
	conversation,
	navigateToConversation,
	navigateToToast,
	setSystemButtonActivated,
	setSystemButtonEnabled
)
	return Roact.createElement(EditChatMembersContainer, {
		topBarHeight = p.getScreenProps("topBarHeight", 0),
		conversation = conversation,
		navigateToConversation = navigateToConversation,
		navigateToToast = navigateToToast,
		setSystemButtonActivated = setSystemButtonActivated,
		setSystemButtonEnabled = setSystemButtonEnabled,
	})
end

local function RootedEditChatMembersContainer(data)
	local parentContainer = React.useContext(ParentContainerContext)
	local navigateToConversation = data.navigateToConversation
	local openFriendsChatConversation = parentContainer.openFriendsChatConversation
	local navigateToConversation2 = React.useCallback(function(p)
		openFriendsChatConversation(p):andThen(function(flag)
			if not flag then
				Logger:warning("Failed to navigate to Friends Chat conversation {}", p)
				navigateToConversation(p)
			end
		end)
	end, { navigateToConversation, openFriendsChatConversation })

	return renderContainer(
		data.navigation,
		data.conversation,
		navigateToConversation2,
		data.navigateToToast,
		data.setSystemButtonActivated,
		data.setSystemButtonEnabled
	)
end

local EditChatMembersScreen = Roact.PureComponent:extend("EditChatMembersScreen")
EditChatMembersScreen.defaultProps = {}

local function getTabBarVisible(p) -- 1 equivalent call inferred from this helper
	local navigation = p and p.navigation
	return if navigation and navigation.getScreenProps then navigation.getScreenProps("wideMode", false) else false
end

function EditChatMembersScreen:navigationOptions()
	local tabBarVisible = getTabBarVisible(self) -- inferred equivalent call
	return { tabBarVisible = tabBarVisible }
end

function EditChatMembersScreen:init()
	if FFlagAppChatIxpScreenExposure then
		self.ixpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			"Party.ChatMembersPage"
		)
	else
		self.ixpSubscription = nil
	end

	function self.navigateToConversation(conversationId)
		Logger:info("Navigate To Conversation: {} from {screen}", conversationId)
		self.props.navigation.navigate(EnumScreens.ChatConversation, {
			conversationId = conversationId,
			isRooted = self.props.navigation.getParam("isRooted", false),
		})
	end

	function self.navigateToToast(text)
		Logger:info("Navigate To Toast from {screen}")
		self.props.navigation.navigate(EnumScreens.RoactChatToast, text)
	end

	function self.setSystemButtonActivated(systemButtonActivated)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.EditChatMembers, {
			systemButtonActivated = systemButtonActivated,
		})
	end

	function self.setSystemButtonEnabled(systemButtonEnabled)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.EditChatMembers, {
			systemButtonEnabled = systemButtonEnabled,
		})
	end
end

function EditChatMembersScreen:render()
	local notNil = ArgCheck.isNotNil(self.props.navigation, "navigation in EditChatMembersScreen")

	local param = notNil.getParam("conversation", nil)
	if not param then
		Logger:warning("Conversation info required to open {screen}")
		return nil
	end

	if notNil.getParam("isRooted", false) then
		return Roact.createElement(RootedEditChatMembersContainer, {
			navigation = notNil,
			conversation = param,
			navigateToConversation = self.navigateToConversation,
			navigateToToast = self.navigateToToast,
			setSystemButtonActivated = self.setSystemButtonActivated,
			setSystemButtonEnabled = self.setSystemButtonEnabled,
		})
	end

	return renderContainer(
		notNil,
		param,
		self.navigateToConversation,
		self.navigateToToast,
		self.setSystemButtonActivated,
		self.setSystemButtonEnabled
	)
end

function EditChatMembersScreen:didMount()
	Logger:info("{screen} mounted")
	local topBarStore = GetTopBarStore(false)
	topBarStore.setScreenTopBar(EnumScreens.EditChatMembers, {
		headerText = { raw = "Feature.Chat.Label.AddFriends", shouldLocalize = true },
		backButtonEnabled = true,
		systemButtonText = "Feature.Chat.Action.Add",
	})

	self.setSystemButtonEnabled(false)
end

function EditChatMembersScreen:willUnmount()
	GetTopBarStore(false).clearScreenTopBar(EnumScreens.EditChatMembers)
	if self.ixpSubscription then
		self.ixpSubscription.remove()
	end
end

return EditChatMembersScreen