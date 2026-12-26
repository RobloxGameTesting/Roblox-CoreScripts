local FriendsLanding = script:FindFirstAncestor("FriendsLanding")

local dependencies = require(FriendsLanding.dependencies)
local RoactNavigation = dependencies.RoactNavigation
local EnumScreens = require(FriendsLanding.EnumScreens)
local ModalStackNavigator = require(FriendsLanding.Navigator.ModalStackNavigator)
local toastScreen = dependencies.SocialLibraries.Components.ToastScreen

local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(
	{
		{
			ModalStackNavigator = {
				screen = ModalStackNavigator,
				navigationOptions = {
					transparent = true,
					absorbInputSelectable = false,
				},
			},
		},
		{
			[EnumScreens.GenericToast] = {
				screen = toastScreen,
				navigationOptions = {
					overlayEnabled = true,
					overlayTransparency = 1,
					absorbInput = false,
				},
			},
		},
	},
	{ mode = RoactNavigation.StackPresentationStyle.Overlay }
)

return robloxStackNavigator