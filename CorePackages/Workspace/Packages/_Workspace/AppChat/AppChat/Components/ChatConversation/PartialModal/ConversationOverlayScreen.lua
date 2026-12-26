local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local EnumScreens = require(AppChat.EnumScreens)
local useNavigation = require(parent.Navigation).useNavigation

local ConversationOverlayContainer = require(script.Parent.ConversationOverlayContainer)

local function ConversationOverlayScreen(_)
	local navigation = useNavigation()
	local param = navigation and navigation.getParam("conversationId", nil)
	local dismissModal = React.useCallback(function()
		if navigation and navigation.state.routeName == EnumScreens.ConversationOverlay then
			navigation.goBack(navigation.state.key)
		end
	end, { navigation })

	return React.createElement(ConversationOverlayContainer, {
		conversationId = param,
		dismissModal = dismissModal,
	})
end

return ConversationOverlayScreen