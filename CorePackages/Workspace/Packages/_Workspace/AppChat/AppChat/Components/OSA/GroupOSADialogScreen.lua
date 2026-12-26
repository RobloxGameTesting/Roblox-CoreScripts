local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useNavigation = require(parent.Navigation).useNavigation

local AppChatNetworking = require(parent.AppChatNetworking)
local api = AppChatNetworking.rodux.GetConversationDetails.API
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)

local EnumScreens = require(AppChat.EnumScreens)
local GroupOSADialog = require(script.Parent.GroupOSADialog)

local function GroupOSADialogScreen()
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local param = navigation.getParam("conversationId", nil)
	local param2 = navigation.getParam("impressionId", nil)
	local param3 = navigation.getParam("modalVariant", nil)

	local onClose = React.useCallback(function()
		if navigation.isFocused() then
			navigation.goBack()
		end
	end, { navigation })

	local onJoin = React.useCallback(function()
		if param then
			dispatch(api(param))
		end
		navigation.navigate(EnumScreens.ChatConversation, {
			conversationId = param,
			isNavigatedFromGroupOSAJoin = true,
		})
	end, { navigation, param, dispatch })

	local onDecline = React.useCallback(
		function()
			if param then
				dispatch(RemovedConversation(param))
			end
			if navigation.isFocused() then
				navigation.goBack()
			end
		end,
		{
			navigation,
			dispatch,
			param,
		}
	)

	return React.createElement(GroupOSADialog, {
		conversationId = param,
		onClose = onClose,
		onJoin = onJoin,
		onDecline = onDecline,
		impressionId = param2,
		modalVariant = param3,
	})
end

return GroupOSADialogScreen