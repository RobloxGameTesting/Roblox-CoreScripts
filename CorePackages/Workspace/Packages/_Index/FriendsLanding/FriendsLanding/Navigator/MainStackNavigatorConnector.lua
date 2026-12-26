local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local Roact = dependencies.Roact
local MainStackNavigator = require(FriendsLanding.Navigator.MainStackNavigator)
local FriendsLandingHeaderBar = require(FriendsLanding.Components.FriendsLandingHeaderBar)
local isFromConnectionsHub = require(FriendsLanding.Navigator.isFromConnectionsHub)
local Constants = require(FriendsLanding.Common.Constants)

local FFlagFixFriendsListGapInConnectionsHub = require(FriendsLanding.Flags.FFlagFixFriendsListGapInConnectionsHub)

local MainStackNavigatorConnector = Roact.PureComponent:extend("MainStackNavigatorConnector")

function MainStackNavigatorConnector:render()
	local navigation = self.props.navigation
	local flag = not isFromConnectionsHub(navigation)

	local mainStackNavigator = Roact.createElement(MainStackNavigator, {
		navigation = self.props.navigation,
	})

	return Roact.createFragment({
		layout = Roact.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		topBar =
			if flag then Roact.createElement(FriendsLandingHeaderBar, {
				navigation = self.props.navigation,
			}) else nil,

		navigator = if FFlagFixFriendsListGapInConnectionsHub
			then Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, if flag then -Constants.TOP_BAR_HEIGHT else 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, { MainStackNavigator = mainStackNavigator })
			else mainStackNavigator,
	})
end

MainStackNavigatorConnector.router = MainStackNavigator.router

return MainStackNavigatorConnector