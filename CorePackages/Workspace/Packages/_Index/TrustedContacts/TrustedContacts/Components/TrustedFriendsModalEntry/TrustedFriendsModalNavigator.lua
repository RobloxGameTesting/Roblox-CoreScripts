local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local RoactNavigation = require(parent.RoactNavigation)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local list = {
	{
		[AppPage.TrustedFriendsUserModal] = {
			getScreen = function()
				return require(TrustedContacts.Components.TrustedContactsModal).Screen
			end,
			navigationOptions = {
				renderUnderlyingPage = true,
				disableBackButton = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[AppPage.TrustedFriendsVPCPrologue] = {
			getScreen = function()
				return require(TrustedContacts.Components.TrustedFriendsVPCPrologue).Screen
			end,
			navigationOptions = {
				renderUnderlyingPage = true,
				disableBackButton = true,
				overlayEnabled = true,
			},
		},
	},
}

local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(list, {
	initialRouteName = AppPage.TrustedFriendsUserModal,
	keepVisitedScreensMounted = false,
	backBehavior = RoactNavigation.BackBehavior.History,
})

return robloxStackNavigator