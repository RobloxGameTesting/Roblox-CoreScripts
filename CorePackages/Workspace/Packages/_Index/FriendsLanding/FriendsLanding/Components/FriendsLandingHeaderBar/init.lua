local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact
local withLocalization = dependencies.withLocalization
local RoactNavigation = dependencies.RoactNavigation
local Actions = RoactNavigation.Actions
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local FriendsLandingHeaderBarPresentational = require(script.FriendsLandingHeaderBarPresentational)
local AppHeaderBar = dependencies.AppHeaderBar

local getActiveChildNavigationOptionsSafely = require(FriendsLanding.Navigator.getActiveChildNavigationOptionsSafely)
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface

local FriendsLandingHeaderBar = Roact.PureComponent:extend("FriendsLandingHeaderBar")

function FriendsLandingHeaderBar:init()
	function self.renderLeft(navigation, _, _)
		local makeBackButton = AppHeaderBar.makeBackButton

		if isTenFootInterface() then
			return nil
		end
		return makeBackButton(function()
			navigation.dispatch(Actions.back())
		end)
	end
end

function FriendsLandingHeaderBar:render()
	return FriendsLandingContext.with(function(p)
		local navigation = self.props.navigation
		local activeChildNavigationOptionsSafely = getActiveChildNavigationOptionsSafely(navigation)
		local headerText = activeChildNavigationOptionsSafely.headerText
		return withLocalization({ titleText = headerText.raw })(function(p2)
			local titleText = p2.titleText

			if p.addFriendsPageSearchbarEnabled then
				return Roact.createElement(FriendsLandingHeaderBarPresentational, {
					title = titleText,
					renderLeft = activeChildNavigationOptionsSafely.renderLeft or self.renderLeft(navigation),

					renderCenter = activeChildNavigationOptionsSafely.renderCenter,
					renderRight = activeChildNavigationOptionsSafely.renderRight,
					isSecondary = activeChildNavigationOptionsSafely.useSecondaryHeader,
				})
			end
			return Roact.createElement(FriendsLandingHeaderBarPresentational, {
				title = titleText,
				renderLeft = activeChildNavigationOptionsSafely.renderLeft or self.renderLeft(navigation),
				renderCenter = activeChildNavigationOptionsSafely.renderCenter,
				renderRight = activeChildNavigationOptionsSafely.renderRight,
			})
		end)
	end)
end

return FriendsLandingHeaderBar