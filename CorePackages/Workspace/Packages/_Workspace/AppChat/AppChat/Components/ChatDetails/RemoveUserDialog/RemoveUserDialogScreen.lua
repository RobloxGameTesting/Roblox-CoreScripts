local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)

local RemoveUserDialogContainer = require(script.Parent.RemoveUserDialogContainer)
local Logger = require(script.Parent.Logger)

local RemoveUserDialogScreen = Roact.PureComponent:extend("RemoveUserDialog")
RemoveUserDialogScreen.defaultProps = { navigation = nil }

function RemoveUserDialogScreen:init()
	function self.onRemoveUserDialogClose()
		self.props.navigation.goBack()
	end
end

function RemoveUserDialogScreen:render()
	local navigation = self.props.navigation
	assert(type(navigation) ~= "nil", "RemoveUserDialog should be wrapped with Roact Navigation")

	local param = navigation.getParam("conversationId", nil)
	local param2 = navigation.getParam("participantId", nil)
	if param == nil or param2 == nil then
		Logger:warning("ConversationId and participantId are required to open {screen}")
		return nil
	end

	return Roact.createElement(RemoveUserDialogContainer, {
		conversationId = param,
		participantId = param2,
		onModalClose = self.onRemoveUserDialogClose,
	})
end

function RemoveUserDialogScreen:didMount()
	Logger:info("{screen} mounted")
end

return RemoveUserDialogScreen