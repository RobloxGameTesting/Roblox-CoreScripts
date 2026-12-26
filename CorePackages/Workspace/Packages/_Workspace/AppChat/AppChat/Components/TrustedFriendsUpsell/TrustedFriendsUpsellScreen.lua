local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local result = require(AppChat.Logger):new(script.Name)

local EnumScreens = require(AppChat.EnumScreens)
local useNavigation = require(parent.Navigation).useNavigation

local TrustedFriendsUpsellContainer = require(script.Parent.TrustedFriendsUpsellContainer)

local function TrustedFriendsUpsellScreen(_)
	local navigation = useNavigation()
	local param = navigation and navigation.getParam("userId", nil)
	local param2 = navigation and navigation.getParam("conversationId", nil)
	local param3 = navigation and navigation.getParam("modalVariant", nil)
	local param4 = navigation and navigation.getParam("source", nil)
	local param5 = navigation and navigation.getParam("modalVariantOverride", nil)
	local param6 = navigation and navigation.getParam("onRequestSent", nil)
	local param7 = navigation and navigation.getParam("onRequestAccepted", nil)
	local param8 = navigation and navigation.getParam("onAcknowledged", nil)

	local dismissModal = React.useCallback(function()
		if navigation and navigation.state.routeName == EnumScreens.TrustedConnectionsUpsell then
			navigation.goBack(navigation.state.key)
		end
	end, { navigation })

	if not param then
		result:error("TrustedFriendsUpsellScreen: Missing required userId param", {
			conversationId = param2,
			modalVariant = param3,
		})
		if navigation then
			navigation.goBack()
		end
		return nil
	end

	return React.createElement(TrustedFriendsUpsellContainer, {
		userId = param,
		dismissModal = dismissModal,
		source = param4,
		conversationId = param2,
		analyticsModalVariant = param3,
		modalVariantOverride = param5,
		onRequestSent = param6,
		onRequestAccepted = param7,
		onAcknowledged = param8,
	})
end

return TrustedFriendsUpsellScreen