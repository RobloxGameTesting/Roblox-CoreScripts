local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)

local Roact = require(parent.Roact)

local LeaveGroupDialogContainer = require(script.Parent.LeaveGroupDialogContainer)
local Logger = require(script.Parent.Logger)

local LeaveGroupDialogScreen = Roact.PureComponent:extend("LeaveGroupDialogScreen")
LeaveGroupDialogScreen.defaultProps = { navigation = nil }

function LeaveGroupDialogScreen:init()
	function self.onLeaveGroupDialogClose()
		self.props.navigation.goBack()
	end

	function self.onLeaveGroupSuccess()
		local navigation = self.props.navigation
		if navigation.getParam("isRooted", false) then
			Logger:info("Close rooted ChatDetails after leave from {screen}")
			local screenProps = navigation.getScreenProps("navigateToRootStack", nil)
			if screenProps then
				screenProps()
			elseif navigation.isFocused() then
				navigation.goBack()
			end
			return
		end

		if navigation.getScreenProps("wideMode", false) then
			Logger:info("Navigate To ChatLanding with EmptyConversation from {screen}")

			navigation.navigate(EnumScreens.EmptyConversation)
		else
			Logger:info("Navigate To ChatLanding from {screen}")
			navigation.navigate(EnumScreens.ChatLanding)
		end
	end
end

function LeaveGroupDialogScreen:render()
	local navigation = self.props.navigation
	assert(type(navigation) ~= "nil", "LeaveGroupDialogScreen should be wrapped with Roact Navigation")

	local param = navigation.getParam("conversationId", nil)
	if param == nil then
		Logger:warning("ConversationId is required to open {screen}")
		return nil
	end

	local param2 = navigation.getParam("isRooted", false)

	return Roact.createElement(LeaveGroupDialogContainer, {
		conversationId = param,
		isRooted = param2,
		onModalClose = self.onLeaveGroupDialogClose,
		onLeaveSuccess = self.onLeaveGroupSuccess,
	})
end

function LeaveGroupDialogScreen:didMount()
	Logger:info("{screen} mounted")
end

return LeaveGroupDialogScreen