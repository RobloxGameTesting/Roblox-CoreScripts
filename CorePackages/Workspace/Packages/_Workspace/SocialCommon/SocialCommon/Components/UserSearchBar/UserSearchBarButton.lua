local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Localization = require(parent.Localization)

local useLocalization = Localization.Hooks.useLocalization
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local useIsWideMode = require(SocialCommon.Hooks.useIsWideMode)
local UserSearchBar = require(SocialCommon.Components.UserSearchBar.UserSearchBar)

return function(p)
	local isWideMode = useIsWideMode()
	local localization = useLocalization({
		searchPlaceholderText = "Feature.AddFriends.Label.InputPlaceholder.SearchForPeopleAltCapitalization",
	})

	return React.createElement(ImageSetButton, {
		BackgroundTransparency = 1,
		Size = if isWideMode then UDim2.fromOffset(400, 48) else UDim2.new(1, 0, 0, 48),
		Position = UDim2.new(0, 0, 0, 0),
		[React.Event.Activated] = p.onActivated,
	}, {
		SearchBar = React.createElement(UserSearchBar, {
			isDisabled = true,
			searchPlaceholderText = localization.searchPlaceholderText,
		}),
	})
end