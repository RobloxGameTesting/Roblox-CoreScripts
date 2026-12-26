local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local parent = FriendsLanding.Parent

local RoactNavigation = dependencies.RoactNavigation
local EnumScreens = require(FriendsLanding.EnumScreens)
local MainStackNavigatorConnector = require(FriendsLanding.Navigator.MainStackNavigatorConnector)
local FriendsLandingFilter = require(FriendsLanding.Components.FriendsLandingFilter)
local FriendsLandingContextualMenu = require(FriendsLanding.Components.FriendsLandingContextualMenu)
local DiscoverabilityOverlay = dependencies.DiscoverabilityOverlay
local Roact = dependencies.Roact
local React = require(FriendsLanding.Parent.React)
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local ProfileQRCodePageWrapper = require(FriendsLanding.Navigator.ProfileQRCodePageWrapper)

local DiscoverabilityWrapped = Roact.PureComponent:extend("DiscoverabilityWrapped")

function DiscoverabilityWrapped:render()
	return FriendsLandingContext.with(function(context)
		return Roact.createElement(DiscoverabilityOverlay, {
			navigation = self.props.navigation,
			context = context,
		})
	end)
end

local list = {
	{
		MainStackNavigator = {
			screen = MainStackNavigatorConnector,
			navigationOptions = { overlayTransparency = 1 },
		},
	},

	{
		[EnumScreens.FilterByModal] = { screen = FriendsLandingFilter },
	},
	{ [EnumScreens.ContextualMenu] = FriendsLandingContextualMenu },
	{ [EnumScreens.ProfileQRCodePage] = ProfileQRCodePageWrapper },
}

local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(list, {
	defaultNavigationOptions = {
		overlayEnabled = true,
		absorbInput = true,
		absorbInputSelectable = false,
	},
	mode = RoactNavigation.StackPresentationStyle.Overlay,
})

return robloxStackNavigator