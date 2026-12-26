local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)

local TrustedFriendsModalNavigator = require(script.Parent.TrustedFriendsModalNavigator)
local useExternalNavigationSetUp = require(script.Parent.useExternalNavigationSetUp)

local Types = require(TrustedContacts.Common.Types)

local function TrustedFriendsModalEntry(props)
	local navigation = props.navigation

	local appContainer = React.useMemo(function()
		return RoactNavigation.createAppContainer(TrustedFriendsModalNavigator)
	end, {})

	local v = if navigation then navigation.getParam("props") else props
	local v2 = if navigation then TrustedFriendsModalNavigator else appContainer
	local externalNavigation = useExternalNavigationSetUp({
		navigation = navigation,
		onClosed = v.onClosed,
	})

	return React.createElement(v2, {
		navigation = navigation,
		screenProps = {
			modalProps = {
				userId = v.userId,
				source = v.source,
				isVerticallyConstrained = v.isVerticallyConstrained,

				onRequestAccepted = v.onRequestAccepted,
				onRequestSent = v.onRequestSent,
				onAcknowledged = v.onAcknowledged,

				modalVariantOverride = v.modalVariantOverride,
				tokens = v.tokens,
				sentFromQrCode = v.sentFromQrCode,
				onClosed = nil,
			},

			externalNavigation = externalNavigation,
		},
	})
end

local ClassWrapper = React.PureComponent:extend("classWrapper")
function ClassWrapper:render()
	return React.createElement(TrustedFriendsModalEntry, self.props)
end
ClassWrapper.router = TrustedFriendsModalNavigator.router

return ClassWrapper