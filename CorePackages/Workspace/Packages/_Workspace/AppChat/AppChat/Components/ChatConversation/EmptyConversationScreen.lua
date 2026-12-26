local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)

local EmptyConversationPage = require(script.Parent.EmptyConversationPage)

local EmptyConversationScreen = Roact.PureComponent:extend("EmptyConversationScreen")
EmptyConversationScreen.defaultProps = { navigation = nil }

function EmptyConversationScreen:render()
	local navigation = self.props.navigation
	assert(type(navigation) ~= "nil", "ChatConversationScreen should be wrapped with Roact Navigation")

	return Roact.createElement(EmptyConversationPage, {
		topBarHeight = navigation.getScreenProps("topBarHeight", 0),
	})
end

return EmptyConversationScreen