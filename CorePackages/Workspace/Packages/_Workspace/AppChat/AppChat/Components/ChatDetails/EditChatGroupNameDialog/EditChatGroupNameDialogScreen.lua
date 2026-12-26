local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)

local EditChatGroupNameDialogContainer = require(script.Parent.EditChatGroupNameDialogContainer)
local Logger = require(script.Parent.Logger)

local EditChatGroupNameDialogScreen = Roact.PureComponent:extend("EditChatGroupNameDialogScreen")
EditChatGroupNameDialogScreen.defaultProps = { navigation = nil }

function EditChatGroupNameDialogScreen:init()
	function self.onEditChatGroupNameDialogClose()
		self.props.navigation.goBack()
	end
end

function EditChatGroupNameDialogScreen:render()
	local navigation = self.props.navigation
	assert(type(navigation) ~= "nil", "EditChatGroupNameDialogScreen should be wrapped with Roact Navigation")

	local param = navigation.getParam("conversationId", nil)
	if param == nil then
		Logger:warning("ConversationId is required to open {screen}")
		return nil
	end

	return Roact.createElement(EditChatGroupNameDialogContainer, {
		conversationId = param,
		onModalClose = self.onEditChatGroupNameDialogClose,
	})
end

function EditChatGroupNameDialogScreen:didMount()
	Logger:info("{screen} mounted")
end

return EditChatGroupNameDialogScreen