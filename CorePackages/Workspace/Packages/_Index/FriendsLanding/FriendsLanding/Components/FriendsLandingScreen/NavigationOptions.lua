local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact
local LocalizedKeys = require(FriendsLanding.Enums.LocalizedKeys)

local HeaderBarRightView = require(FriendsLanding.Components.HeaderBarRightView)

return function(props)
	return {
		headerText = {
			raw = LocalizedKeys.FriendsHeader.rawValue(),
			shouldLocalize = true,
		},
		useSecondaryHeader = true,
		shouldExitNavigation = false,
		tabBarVisible = false,
		renderRight = function()
			return Roact.createElement(HeaderBarRightView, props)
		end,
		transparent = true,
		absorbInputSelectable = false,
	}
end