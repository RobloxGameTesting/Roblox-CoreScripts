local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local Roact = dependencies.Roact
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local FriendsLandingContainer = require(FriendsLanding.Components.FriendsLandingContainer)

local FriendsLandingScreen = Roact.PureComponent:extend("FriendsLandingScreen")

FriendsLandingScreen.defaultProps = { friends = {} }

function FriendsLandingScreen:render()
	return FriendsLandingContext.with(function(_)
		return Roact.createElement(FriendsLandingContainer, {})
	end)
end

return FriendsLandingScreen